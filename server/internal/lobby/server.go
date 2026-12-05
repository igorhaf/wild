package lobby

import (
	"bytes"
	"context"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"regexp"
	"sync"
	"time"

	"anima-wilds/server/internal/protocol"
	"github.com/coder/websocket"
)

const (
	maxConnections = 32
	maxRooms       = 64
	maxRoomMembers = 8
	readTimeout    = 30 * time.Second
	writeTimeout   = 5 * time.Second
)

var clientIDPattern = regexp.MustCompile(`^[a-zA-Z0-9_-]{1,32}$`)

type hello struct {
	ClientID string `json:"client_id"`
	Nonce    string `json:"nonce"`
}

type roomRequest struct {
	RoomID string `json:"room_id,omitempty"`
}

type pingRequest struct {
	Nonce string `json:"nonce"`
}

type wireError struct {
	Code    string `json:"code"`
	Message string `json:"message"`
}

type room struct {
	members map[string]struct{}
}

// Server owns only local, volatile lobby state. It has no progression authority or persistence.
type Server struct {
	mu          sync.Mutex
	rooms       map[string]*room
	nextRoom    uint64
	connections int
}

func NewHandler() http.Handler {
	s := &Server{rooms: make(map[string]*room)}
	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "text/plain; charset=utf-8")
		_, _ = io.WriteString(w, "ok\n")
	})
	mux.HandleFunc("GET /ws", s.handleWebSocket)
	return mux
}

// Listen rejects public and wildcard bind addresses; this prototype is loopback-only.
func Listen(address string) (net.Listener, error) {
	listener, err := net.Listen("tcp", address)
	if err != nil {
		return nil, err
	}
	tcp, ok := listener.Addr().(*net.TCPAddr)
	if !ok || tcp.IP == nil || !tcp.IP.IsLoopback() {
		_ = listener.Close()
		return nil, fmt.Errorf("lobby must bind to a loopback IP address")
	}
	return listener, nil
}

func (s *Server) handleWebSocket(w http.ResponseWriter, r *http.Request) {
	s.mu.Lock()
	if s.connections >= maxConnections {
		s.mu.Unlock()
		http.Error(w, "connection limit reached", http.StatusServiceUnavailable)
		return
	}
	s.connections++
	s.mu.Unlock()
	defer func() {
		s.mu.Lock()
		s.connections--
		s.mu.Unlock()
	}()

	conn, err := websocket.Accept(w, r, nil)
	if err != nil {
		return
	}
	conn.SetReadLimit(protocol.HeaderSize + protocol.MaxPayload)
	defer conn.CloseNow()
	s.serveConnection(conn)
}

func (s *Server) serveConnection(conn *websocket.Conn) {
	ctx, cancel := context.WithTimeout(context.Background(), readTimeout)
	defer cancel()
	messageType, data, err := conn.Read(ctx)
	if err != nil || messageType != websocket.MessageBinary {
		return
	}
	frame, err := protocol.Parse(data)
	if err != nil || frame.Kind != 1 || frame.Sequence != 1 {
		return
	}
	var request hello
	if err := decodePayload(frame.Payload, &request); err != nil || !clientIDPattern.MatchString(request.ClientID) || len(request.Nonce) < 16 || len(request.Nonce) > 64 {
		s.writeError(conn, 1, "invalid_hello", "hello fields are invalid")
		return
	}
	sessionID, err := randomID()
	if err != nil {
		return
	}
	defer s.leaveSession(sessionID)
	ack, err := json.Marshal(map[string]any{"client_id": request.ClientID, "nonce": request.Nonce, "session_id": sessionID, "server_version": protocol.Version})
	if err != nil || s.writeFrame(conn, protocol.Frame{Version: protocol.Version, Kind: 2, Sequence: 1, Payload: ack}) != nil {
		return
	}

	expectedSequence := uint32(2)
	responseSequence := uint32(2)
	for {
		readCtx, readCancel := context.WithTimeout(context.Background(), readTimeout)
		messageType, data, err = conn.Read(readCtx)
		readCancel()
		if err != nil || messageType != websocket.MessageBinary {
			return
		}
		frame, err = protocol.Parse(data)
		if err != nil || frame.Sequence != expectedSequence {
			return
		}
		expectedSequence++
		var response protocol.Frame
		switch frame.Kind {
		case 3:
			if err := decodePayload(frame.Payload, &struct{}{}); err != nil {
				s.writeError(conn, responseSequence, "invalid_message", "create room payload must be an empty object")
				responseSequence++
				continue
			}
			roomID, createErr := s.createRoom(sessionID)
			if createErr != nil {
				s.writeError(conn, responseSequence, "room_limit", createErr.Error())
				responseSequence++
				continue
			}
			payload, _ := json.Marshal(map[string]any{"room_id": roomID, "host": true, "member_count": 1})
			response = protocol.Frame{Version: protocol.Version, Kind: 5, Sequence: responseSequence, Payload: payload}
		case 4:
			var join roomRequest
			if err := decodePayload(frame.Payload, &join); err != nil || join.RoomID == "" {
				s.writeError(conn, responseSequence, "invalid_message", "join room requires room_id")
				responseSequence++
				continue
			}
			memberCount, joinErr := s.joinRoom(join.RoomID, sessionID)
			if joinErr != nil {
				s.writeError(conn, responseSequence, "join_failed", joinErr.Error())
				responseSequence++
				continue
			}
			payload, _ := json.Marshal(map[string]any{"room_id": join.RoomID, "host": false, "member_count": memberCount})
			response = protocol.Frame{Version: protocol.Version, Kind: 5, Sequence: responseSequence, Payload: payload}
		case 7:
			var ping pingRequest
			if err := decodePayload(frame.Payload, &ping); err != nil || len(ping.Nonce) < 1 || len(ping.Nonce) > 64 {
				s.writeError(conn, responseSequence, "invalid_ping", "ping nonce is invalid")
				responseSequence++
				continue
			}
			payload, _ := json.Marshal(ping)
			response = protocol.Frame{Version: protocol.Version, Kind: 7, Sequence: responseSequence, Payload: payload}
		default:
			s.writeError(conn, responseSequence, "unsupported_operation", "message is not supported by the local lobby")
			responseSequence++
			continue
		}
		if s.writeFrame(conn, response) != nil {
			return
		}
		responseSequence++
	}
}

func (s *Server) createRoom(sessionID string) (string, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if len(s.rooms) >= maxRooms {
		return "", errors.New("room limit reached")
	}
	s.nextRoom++
	roomID := fmt.Sprintf("room-%06d", s.nextRoom)
	s.rooms[roomID] = &room{members: map[string]struct{}{sessionID: {}}}
	return roomID, nil
}

func (s *Server) joinRoom(roomID, sessionID string) (int, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	r, ok := s.rooms[roomID]
	if !ok {
		return 0, errors.New("room does not exist")
	}
	if _, exists := r.members[sessionID]; !exists && len(r.members) >= maxRoomMembers {
		return 0, errors.New("room is full")
	}
	r.members[sessionID] = struct{}{}
	return len(r.members), nil
}

func (s *Server) leaveSession(sessionID string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	for roomID, r := range s.rooms {
		delete(r.members, sessionID)
		if len(r.members) == 0 {
			delete(s.rooms, roomID)
		}
	}
}

func (s *Server) writeError(conn *websocket.Conn, sequence uint32, code, message string) {
	payload, _ := json.Marshal(wireError{Code: code, Message: message})
	_ = s.writeFrame(conn, protocol.Frame{Version: protocol.Version, Kind: 6, Sequence: sequence, Payload: payload})
}

func (s *Server) writeFrame(conn *websocket.Conn, frame protocol.Frame) error {
	data, err := frame.MarshalBinary()
	if err != nil {
		return err
	}
	ctx, cancel := context.WithTimeout(context.Background(), writeTimeout)
	defer cancel()
	return conn.Write(ctx, websocket.MessageBinary, data)
}

func decodePayload(data []byte, target any) error {
	decoder := json.NewDecoder(bytes.NewReader(data))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(target); err != nil {
		return err
	}
	var extra any
	if err := decoder.Decode(&extra); err != io.EOF {
		return errors.New("payload must contain exactly one JSON value")
	}
	return nil
}

func randomID() (string, error) {
	bytes := make([]byte, 16)
	if _, err := rand.Read(bytes); err != nil {
		return "", err
	}
	return hex.EncodeToString(bytes), nil
}
