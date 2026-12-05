package lobby

import (
	"bytes"
	"context"
	"crypto/rand"
	"crypto/subtle"
	"encoding/binary"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"regexp"
	"strings"
	"sync"
	"time"

	"anima-wilds/server/internal/protocol"
	authoritativeArena "anima-wilds/server/internal/simulation/arena"
	"anima-wilds/server/internal/simulation/cooperative"
	"github.com/coder/websocket"
)

const (
	maxConnections     = 32
	maxRooms           = 64
	maxRoomMembers     = 8
	messageRate        = 120.0
	messageBurst       = 180.0
	readTimeout        = 30 * time.Second
	writeTimeout       = 5 * time.Second
	snapshotEvery      = 6
	arenaSnapshotEvery = 1
)

var clientIDPattern = regexp.MustCompile(`^[a-zA-Z0-9_-]{1,32}$`)

type hello struct {
	ClientID string `json:"client_id"`
	Nonce    string `json:"nonce"`
}

type roomRequest struct {
	RoomID         string `json:"room_id,omitempty"`
	ReconnectToken string `json:"reconnect_token,omitempty"`
}

type pingRequest struct {
	Nonce string `json:"nonce"`
}

type wireError struct {
	Code    string `json:"code"`
	Message string `json:"message"`
}

type startRequest struct{}

type room struct {
	members      map[string]struct{}
	order        []string
	host         string
	game         *cooperative.Game
	arenaGame    *authoritativeArena.Game
	resumeTokens [2]string
}

type clientSession struct {
	id            string
	clientID      string
	roomID        string
	conn          *websocket.Conn
	writeMu       sync.Mutex
	writeSequence uint32
	rateTokens    float64
	rateBurst     float64
	ratePerSecond float64
	rateUpdatedAt time.Time
}

func (c *clientSession) write(version, kind byte, payload []byte) error {
	c.writeMu.Lock()
	defer c.writeMu.Unlock()
	frame, err := (protocol.Frame{Version: version, Kind: kind, Sequence: c.writeSequence, Payload: payload}).MarshalBinary()
	if err != nil {
		return err
	}
	ctx, cancel := context.WithTimeout(context.Background(), writeTimeout)
	defer cancel()
	if err := c.conn.Write(ctx, websocket.MessageBinary, frame); err != nil {
		return err
	}
	c.writeSequence++
	return nil
}

func (c *clientSession) allowMessage(now time.Time) bool {
	if c.rateUpdatedAt.IsZero() {
		c.rateTokens = c.rateBurst
		c.rateUpdatedAt = now
	} else if now.After(c.rateUpdatedAt) {
		c.rateTokens += now.Sub(c.rateUpdatedAt).Seconds() * c.ratePerSecond
		if c.rateTokens > c.rateBurst {
			c.rateTokens = c.rateBurst
		}
		c.rateUpdatedAt = now
	}
	if c.rateTokens < 1 {
		return false
	}
	c.rateTokens--
	return true
}

type delivery struct {
	client  *clientSession
	version byte
	kind    byte
	payload []byte
}

// Server owns volatile lobby and cooperative match state; it grants no profile rewards.
type Server struct {
	mu                sync.Mutex
	rooms             map[string]*room
	sessions          map[string]*clientSession
	nextRoom          uint64
	connections       int
	shutdownToken     string
	shutdownRequested chan struct{}
	shutdownOnce      sync.Once
	seedSource        func() (uint64, error)
	messageRate       float64
	messageBurst      float64
}

func NewServer(shutdownToken ...string) *Server {
	token := ""
	if len(shutdownToken) > 0 {
		token = shutdownToken[0]
	}
	return &Server{rooms: make(map[string]*room), sessions: make(map[string]*clientSession), shutdownToken: token, shutdownRequested: make(chan struct{}), seedSource: randomSeed, messageRate: messageRate, messageBurst: messageBurst}
}

func NewHandler() http.Handler { return NewServer().Handler() }

func (s *Server) Handler() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "text/plain; charset=utf-8")
		_, _ = io.WriteString(w, "ok\n")
	})
	mux.HandleFunc("GET /ws", s.handleWebSocket)
	mux.HandleFunc("POST /shutdown", func(w http.ResponseWriter, r *http.Request) {
		provided := strings.TrimPrefix(r.Header.Get("Authorization"), "Bearer ")
		if s.shutdownToken == "" || len(provided) != len(s.shutdownToken) || subtle.ConstantTimeCompare([]byte(provided), []byte(s.shutdownToken)) != 1 {
			http.Error(w, "forbidden", http.StatusForbidden)
			return
		}
		s.shutdownOnce.Do(func() { close(s.shutdownRequested) })
		w.WriteHeader(http.StatusAccepted)
	})
	return mux
}

func (s *Server) ShutdownRequested() <-chan struct{} { return s.shutdownRequested }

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

func (s *Server) RunTicks(ctx context.Context) {
	ticker := time.NewTicker(time.Second / cooperative.TickRate)
	defer ticker.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			s.TickOnce()
		}
	}
}

func (s *Server) TickOnce() {
	s.mu.Lock()
	var deliveries []delivery
	for _, currentRoom := range s.rooms {
		if currentRoom.game != nil && currentRoom.game.Status() == "running" {
			snapshot, result := currentRoom.game.Step()
			if snapshot.Tick%snapshotEvery == 0 || result != nil {
				snapshotPayload, _ := json.Marshal(snapshot)
				for _, sessionID := range currentRoom.order {
					client := s.sessions[sessionID]
					if client == nil {
						continue
					}
					deliveries = append(deliveries, delivery{client: client, version: protocol.Version2, kind: 10, payload: snapshotPayload})
					if result != nil {
						resultPayload, _ := json.Marshal(result)
						deliveries = append(deliveries, delivery{client: client, version: protocol.Version2, kind: 11, payload: resultPayload})
					}
				}
			}
		}
		if currentRoom.arenaGame != nil && currentRoom.arenaGame.Status() == "running" {
			snapshot, result := currentRoom.arenaGame.Step()
			if snapshot.Tick%arenaSnapshotEvery == 0 || result != nil {
				snapshotPayload, _ := json.Marshal(snapshot)
				for _, sessionID := range currentRoom.order {
					client := s.sessions[sessionID]
					if client == nil {
						continue
					}
					deliveries = append(deliveries, delivery{client: client, version: protocol.Version3, kind: 15, payload: snapshotPayload})
					if result != nil {
						resultPayload, _ := json.Marshal(result)
						deliveries = append(deliveries, delivery{client: client, version: protocol.Version3, kind: 16, payload: resultPayload})
					}
				}
			}
		}
	}
	s.mu.Unlock()
	s.deliver(deliveries)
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
	messageType, data, err := conn.Read(ctx)
	cancel()
	if err != nil || messageType != websocket.MessageBinary {
		return
	}
	frame, err := protocol.Parse(data)
	if err != nil || frame.Version != protocol.Version || frame.Kind != 1 || frame.Sequence != 1 {
		return
	}
	var request hello
	if err := decodePayload(frame.Payload, &request); err != nil || !clientIDPattern.MatchString(request.ClientID) || len(request.Nonce) < 16 || len(request.Nonce) > 64 {
		s.writeRawError(conn, protocol.Version, 1, "invalid_hello", "hello fields are invalid")
		return
	}
	sessionID, err := randomID()
	if err != nil {
		return
	}
	client := &clientSession{id: sessionID, clientID: request.ClientID, conn: conn, writeSequence: 1, rateTokens: s.messageBurst, rateBurst: s.messageBurst, ratePerSecond: s.messageRate, rateUpdatedAt: time.Now()}
	s.mu.Lock()
	s.sessions[sessionID] = client
	s.mu.Unlock()
	defer s.removeSession(client)
	ack, err := json.Marshal(map[string]any{"client_id": request.ClientID, "nonce": request.Nonce, "session_id": sessionID, "server_version": protocol.Version})
	if err != nil || client.write(protocol.Version, 2, ack) != nil {
		return
	}

	expectedSequence := uint32(2)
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
		if !client.allowMessage(time.Now()) {
			s.writeError(client, frame.Version, "rate_limited", "session message rate exceeded")
			return
		}
		s.handleMessage(client, frame)
	}
}

func (s *Server) handleMessage(client *clientSession, frame protocol.Frame) {
	if frame.Version == protocol.Version {
		s.handleLobbyMessage(client, frame)
		return
	}
	if frame.Version == protocol.Version2 {
		s.handleGameMessage(client, frame)
		return
	}
	if frame.Version == protocol.Version3 {
		s.handleArenaMessage(client, frame)
		return
	}
	s.writeError(client, frame.Version, "unsupported_version", "protocol version is not supported")
}

func (s *Server) handleLobbyMessage(client *clientSession, frame protocol.Frame) {
	switch frame.Kind {
	case 3:
		if err := decodePayload(frame.Payload, &struct{}{}); err != nil {
			s.writeError(client, protocol.Version, "invalid_message", "create room payload must be an empty object")
			return
		}
		roomID, createErr := s.createRoom(client)
		if createErr != nil {
			s.writeError(client, protocol.Version, "room_limit", createErr.Error())
			return
		}
		payload, _ := json.Marshal(map[string]any{"room_id": roomID, "host": true, "member_count": 1})
		_ = client.write(protocol.Version, 5, payload)
	case 4:
		var join roomRequest
		if err := decodePayload(frame.Payload, &join); err != nil || join.RoomID == "" {
			s.writeError(client, protocol.Version, "invalid_message", "join room requires room_id")
			return
		}
		memberCount, joinErr := s.joinRoom(join.RoomID, client)
		if joinErr != nil {
			s.writeError(client, protocol.Version, "join_failed", joinErr.Error())
			return
		}
		payload, _ := json.Marshal(map[string]any{"room_id": join.RoomID, "host": false, "member_count": memberCount})
		_ = client.write(protocol.Version, 5, payload)
		if memberCount == 2 {
			s.mu.Lock()
			r := s.rooms[join.RoomID]
			var host *clientSession
			if r != nil {
				host = s.sessions[r.host]
			}
			s.mu.Unlock()
			if host != nil {
				hostPayload, _ := json.Marshal(map[string]any{"room_id": join.RoomID, "host": true, "member_count": memberCount})
				_ = host.write(protocol.Version, 5, hostPayload)
			}
		}
	case 7:
		var ping pingRequest
		if err := decodePayload(frame.Payload, &ping); err != nil || len(ping.Nonce) < 1 || len(ping.Nonce) > 64 {
			s.writeError(client, protocol.Version, "invalid_ping", "ping nonce is invalid")
			return
		}
		payload, _ := json.Marshal(ping)
		_ = client.write(protocol.Version, 7, payload)
	default:
		s.writeError(client, protocol.Version, "unsupported_operation", "message is not supported by the lobby")
	}
}

func (s *Server) handleGameMessage(client *clientSession, frame protocol.Frame) {
	switch frame.Kind {
	case 8:
		if err := decodePayload(frame.Payload, &startRequest{}); err != nil {
			s.writeError(client, protocol.Version2, "invalid_start", "start payload must be an empty object")
			return
		}
		deliveries, err := s.startGame(client)
		if err != nil {
			s.writeError(client, protocol.Version2, "start_rejected", err.Error())
			return
		}
		s.deliver(deliveries)
	case 9:
		var input cooperative.Input
		if err := decodePayload(frame.Payload, &input); err != nil {
			s.writeError(client, protocol.Version2, "invalid_input", "input schema is invalid")
			return
		}
		if err := s.queueGameInput(client, input); err != nil {
			s.writeError(client, protocol.Version2, "input_rejected", err.Error())
		}
	case 12:
		var resume roomRequest
		if err := decodePayload(frame.Payload, &resume); err != nil || resume.RoomID == "" || len(resume.ReconnectToken) != 32 {
			s.writeError(client, protocol.Version2, "resume_rejected", "resume requires a room ID and reconnect token")
			return
		}
		payload, err := s.resumeGame(client, resume)
		if err != nil {
			s.writeError(client, protocol.Version2, "resume_rejected", err.Error())
			return
		}
		_ = client.write(protocol.Version2, 11, payload)
	default:
		s.writeError(client, protocol.Version2, "unsupported_operation", "message is not supported by the match server")
	}
}

func (s *Server) handleArenaMessage(client *clientSession, frame protocol.Frame) {
	switch frame.Kind {
	case 13:
		if err := protocol.ValidateArenaStart(frame.Payload); err != nil {
			s.writeError(client, protocol.Version3, "invalid_start", "arena start payload must be an empty object")
			return
		}
		deliveries, err := s.startArena(client)
		if err != nil {
			s.writeError(client, protocol.Version3, "start_rejected", err.Error())
			return
		}
		s.deliver(deliveries)
	case 14:
		input, err := protocol.DecodeArenaInput(frame.Payload)
		if err != nil {
			s.writeError(client, protocol.Version3, "invalid_input", "arena input schema is invalid")
			return
		}
		if err := s.queueArenaInput(client, authoritativeArena.Input{InputID: input.InputID, Action: input.Action}); err != nil {
			s.writeError(client, protocol.Version3, "input_rejected", err.Error())
		}
	default:
		s.writeError(client, protocol.Version3, "unsupported_operation", "message is not supported by the arena server")
	}
}

func (s *Server) createRoom(client *clientSession) (string, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if client.roomID != "" {
		return "", errors.New("client already belongs to a room")
	}
	if len(s.rooms) >= maxRooms {
		return "", errors.New("room limit reached")
	}
	s.nextRoom++
	roomID := fmt.Sprintf("room-%06d", s.nextRoom)
	s.rooms[roomID] = &room{members: map[string]struct{}{client.id: {}}, order: []string{client.id}, host: client.id}
	client.roomID = roomID
	return roomID, nil
}

func (s *Server) joinRoom(roomID string, client *clientSession) (int, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if client.roomID != "" {
		return 0, errors.New("client already belongs to a room")
	}
	r, ok := s.rooms[roomID]
	if !ok {
		return 0, errors.New("room does not exist")
	}
	if r.game != nil || r.arenaGame != nil {
		return 0, errors.New("room match already started")
	}
	if len(r.members) >= 2 {
		return 0, errors.New("cooperative room requires exactly two players")
	}
	r.members[client.id] = struct{}{}
	r.order = append(r.order, client.id)
	client.roomID = roomID
	return len(r.members), nil
}

func (s *Server) startGame(client *clientSession) ([]delivery, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	r := s.rooms[client.roomID]
	if r == nil || r.host != client.id || len(r.order) != 2 || r.game != nil || r.arenaGame != nil {
		return nil, errors.New("only the host can start a full, idle two-player room")
	}
	seed, err := s.seedSource()
	if err != nil {
		return nil, err
	}
	game, err := cooperative.NewGame(seed, [2]string{r.order[0], r.order[1]})
	if err != nil {
		return nil, err
	}
	r.game = game
	var deliveries []delivery
	snapshot := game.Snapshot()
	for slot, sessionID := range r.order {
		if participant := s.sessions[sessionID]; participant != nil {
			reconnectToken, tokenErr := randomID()
			if tokenErr != nil {
				return nil, tokenErr
			}
			r.resumeTokens[slot] = reconnectToken
			payload, err := json.Marshal(map[string]any{"rules_version": cooperative.RulesVersion, "player_slot": slot, "reconnect_token": reconnectToken, "snapshot": snapshot})
			if err != nil {
				return nil, err
			}
			deliveries = append(deliveries, delivery{client: participant, version: protocol.Version2, kind: 8, payload: payload})
		}
	}
	return deliveries, nil
}

func (s *Server) startArena(client *clientSession) ([]delivery, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	r := s.rooms[client.roomID]
	if r == nil || r.host != client.id || len(r.order) != 2 || r.game != nil || r.arenaGame != nil {
		return nil, errors.New("only the host can start a full, idle two-player arena room")
	}
	seed, err := s.seedSource()
	if err != nil {
		return nil, err
	}
	game, err := authoritativeArena.NewGame(seed, [2]string{r.order[0], r.order[1]}, [2]string{"ember_fox", "moss_badger"})
	if err != nil {
		return nil, err
	}
	r.arenaGame = game
	snapshot := game.Snapshot()
	var deliveries []delivery
	for slot, sessionID := range r.order {
		if participant := s.sessions[sessionID]; participant != nil {
			payload, marshalErr := json.Marshal(map[string]any{"rules_version": authoritativeArena.RulesVersion, "player_slot": slot, "snapshot": snapshot})
			if marshalErr != nil {
				return nil, marshalErr
			}
			deliveries = append(deliveries, delivery{client: participant, version: protocol.Version3, kind: 13, payload: payload})
		}
	}
	return deliveries, nil
}

func (s *Server) resumeGame(client *clientSession, request roomRequest) ([]byte, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if client.roomID != "" {
		return nil, errors.New("session already belongs to a room")
	}
	r := s.rooms[request.RoomID]
	if r == nil || r.game == nil || r.game.Status() == "running" {
		return nil, errors.New("room has no terminal match to resume")
	}
	for slot := range r.resumeTokens {
		expected := r.resumeTokens[slot]
		if expected == "" || len(expected) != len(request.ReconnectToken) || subtle.ConstantTimeCompare([]byte(expected), []byte(request.ReconnectToken)) != 1 {
			continue
		}
		result := r.game.Result()
		if result == nil {
			return nil, errors.New("terminal result is unavailable")
		}
		payload, err := json.Marshal(result)
		if err != nil {
			return nil, err
		}
		r.resumeTokens[slot] = ""
		return payload, nil
	}
	return nil, errors.New("reconnect token is invalid, expired, or already used")
}

func (s *Server) queueGameInput(client *clientSession, input cooperative.Input) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	r := s.rooms[client.roomID]
	if r == nil || r.game == nil {
		return errors.New("client has no active cooperative match")
	}
	return r.game.QueueInput(client.id, input)
}

func (s *Server) queueArenaInput(client *clientSession, input authoritativeArena.Input) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	r := s.rooms[client.roomID]
	if r == nil || r.arenaGame == nil {
		return errors.New("client has no active arena match")
	}
	return r.arenaGame.QueueInput(client.id, input)
}

func (s *Server) removeSession(client *clientSession) {
	s.mu.Lock()
	delete(s.sessions, client.id)
	r := s.rooms[client.roomID]
	if r == nil {
		s.mu.Unlock()
		return
	}
	delete(r.members, client.id)
	for index, sessionID := range r.order {
		if sessionID == client.id {
			r.order = append(r.order[:index], r.order[index+1:]...)
			break
		}
	}
	if r.game != nil && r.game.Status() == "running" {
		r.game.Abort()
	}
	var deliveries []delivery
	if r.game != nil {
		if result := r.game.Result(); result != nil {
			payload, _ := json.Marshal(result)
			for _, sessionID := range r.order {
				if participant := s.sessions[sessionID]; participant != nil {
					deliveries = append(deliveries, delivery{client: participant, version: protocol.Version2, kind: 11, payload: payload})
				}
			}
		}
	}
	if r.arenaGame != nil && r.arenaGame.Status() == "running" {
		r.arenaGame.Abort()
	}
	if r.arenaGame != nil {
		if result := r.arenaGame.Result(); result != nil {
			payload, _ := json.Marshal(result)
			for _, sessionID := range r.order {
				if participant := s.sessions[sessionID]; participant != nil {
					deliveries = append(deliveries, delivery{client: participant, version: protocol.Version3, kind: 16, payload: payload})
				}
			}
		}
	}
	if len(r.members) == 0 {
		delete(s.rooms, client.roomID)
	}
	s.mu.Unlock()
	s.deliver(deliveries)
}

func (s *Server) writeError(client *clientSession, version byte, code, message string) {
	payload, _ := json.Marshal(wireError{Code: code, Message: message})
	kind := byte(6)
	if version == protocol.Version3 {
		kind = 17
	}
	_ = client.write(version, kind, payload)
}

func (s *Server) writeRawError(conn *websocket.Conn, version byte, sequence uint32, code, message string) {
	payload, _ := json.Marshal(wireError{Code: code, Message: message})
	data, err := (protocol.Frame{Version: version, Kind: 6, Sequence: sequence, Payload: payload}).MarshalBinary()
	if err == nil {
		ctx, cancel := context.WithTimeout(context.Background(), writeTimeout)
		defer cancel()
		_ = conn.Write(ctx, websocket.MessageBinary, data)
	}
}

func (s *Server) deliver(deliveries []delivery) {
	for _, item := range deliveries {
		_ = item.client.write(item.version, item.kind, item.payload)
	}
}

func randomID() (string, error) {
	bytes := make([]byte, 16)
	if _, err := rand.Read(bytes); err != nil {
		return "", err
	}
	return hex.EncodeToString(bytes), nil
}

func randomSeed() (uint64, error) {
	var bytes [8]byte
	if _, err := rand.Read(bytes[:]); err != nil {
		return 0, err
	}
	return binary.BigEndian.Uint64(bytes[:]), nil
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
