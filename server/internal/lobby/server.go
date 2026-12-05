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
	"sort"
	"strings"
	"sync"
	"time"

	"anima-wilds/server/internal/protocol"
	authoritativeArena "anima-wilds/server/internal/simulation/arena"
	"anima-wilds/server/internal/simulation/cooperative"
	"github.com/coder/websocket"
)

const (
	maxConnections           = 32
	maxRooms                 = 64
	maxRoomMembers           = 8
	maxPublicRoomsPage       = 16
	messageRate              = 120.0
	messageBurst             = 180.0
	readTimeout              = 30 * time.Second
	writeTimeout             = 5 * time.Second
	arenaReconnectGrace      = 30 * time.Second
	coopReconnectGrace       = 30 * time.Second
	matchmakingBotFillDelay  = 15 * time.Second
	snapshotEvery            = 6
	arenaSnapshotEvery       = 1
	arenaReplaySnapshotEvery = 6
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

type createRoomRequest struct {
	Visibility string `json:"visibility,omitempty"`
}

type publicRoomSummary struct {
	RoomID      string `json:"room_id"`
	MemberCount int    `json:"member_count"`
}

type arenaReplayRequest struct {
	RoomID string `json:"room_id"`
	Stream string `json:"stream"`
	Start  int    `json:"start"`
}

type arenaReplayManifest struct {
	ReplayVersion int    `json:"replay_version"`
	RoomID        string `json:"room_id"`
	RulesVersion  string `json:"rules_version"`
	Seed          string `json:"seed"`
	FinalTick     uint64 `json:"final_tick"`
	Outcome       string `json:"outcome"`
	WinnerSlot    int    `json:"winner_slot"`
	StateHash     string `json:"state_hash"`
	FrameRate     int    `json:"frame_rate"`
	FrameCount    int    `json:"frame_count"`
	CommandCount  int    `json:"command_count"`
	Verified      bool   `json:"verified"`
}

type arenaReplayPage struct {
	RoomID string                        `json:"room_id"`
	Start  int                           `json:"start"`
	Total  int                           `json:"total"`
	Frames []authoritativeArena.Snapshot `json:"frames"`
}

type arenaReplayCommandPage struct {
	RoomID   string                       `json:"room_id"`
	Start    int                          `json:"start"`
	Total    int                          `json:"total"`
	Commands []authoritativeArena.Command `json:"commands"`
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
	members                    map[string]struct{}
	order                      []string
	spectators                 []string
	host                       string
	public                     bool
	game                       *cooperative.Game
	arenaGame                  *authoritativeArena.Game
	teamArenaGame              *authoritativeArena.TeamGame
	arenaBotSlots              [2]bool
	arenaBotSessions           [2]string
	arenaReplaySnapshots       []authoritativeArena.Snapshot
	arenaReplayChecked         bool
	arenaReplayVerified        bool
	resumeTokens               [2]string
	coopDisconnectedUntil      [2]time.Time
	arenaResumeTokens          [2]string
	arenaDisconnectedUntil     [2]time.Time
	teamArenaResumeTokens      [4]string
	teamArenaDisconnectedUntil [4]time.Time
	teamArenaReplaySnapshots   []authoritativeArena.TeamSnapshot
	teamArenaReplayChecked     bool
	teamArenaReplayVerified    bool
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
	mu                      sync.Mutex
	rooms                   map[string]*room
	sessions                map[string]*clientSession
	matchmakingQueue        []string
	matchmakingQueuedAt     map[string]time.Time
	nextRoom                uint64
	connections             int
	shutdownToken           string
	shutdownRequested       chan struct{}
	shutdownOnce            sync.Once
	seedSource              func() (uint64, error)
	messageRate             float64
	messageBurst            float64
	arenaReconnectGrace     time.Duration
	coopReconnectGrace      time.Duration
	matchmakingBotFillDelay time.Duration
}

func NewServer(shutdownToken ...string) *Server {
	token := ""
	if len(shutdownToken) > 0 {
		token = shutdownToken[0]
	}
	return &Server{rooms: make(map[string]*room), sessions: make(map[string]*clientSession), matchmakingQueuedAt: make(map[string]time.Time), shutdownToken: token, shutdownRequested: make(chan struct{}), seedSource: randomSeed, messageRate: messageRate, messageBurst: messageBurst, arenaReconnectGrace: arenaReconnectGrace, coopReconnectGrace: coopReconnectGrace, matchmakingBotFillDelay: matchmakingBotFillDelay}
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
	deliveries := s.fillMatchmakingBotsLocked(time.Now())
	for roomID, currentRoom := range s.rooms {
		if currentRoom.game != nil && currentRoom.game.Status() == "running" {
			paused, expired := cooperativeDisconnectState(currentRoom.coopDisconnectedUntil, time.Now())
			if paused && !expired {
				continue
			}
			var snapshot cooperative.Snapshot
			var result *cooperative.Result
			if expired {
				currentRoom.game.Abort()
				snapshot, result = currentRoom.game.Snapshot(), currentRoom.game.Result()
				currentRoom.coopDisconnectedUntil = [2]time.Time{}
			} else {
				snapshot, result = currentRoom.game.Step()
			}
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
			paused := false
			expired := false
			now := time.Now()
			for _, until := range currentRoom.arenaDisconnectedUntil {
				if until.IsZero() {
					continue
				}
				if now.Before(until) {
					paused = true
				} else {
					expired = true
				}
			}
			if paused && !expired {
				continue
			}
			if !expired {
				s.queueArenaBotInputs(currentRoom)
			}
			var snapshot authoritativeArena.Snapshot
			var result *authoritativeArena.Result
			if expired {
				currentRoom.arenaGame.Abort()
				snapshot, result = currentRoom.arenaGame.Snapshot(), currentRoom.arenaGame.Result()
				currentRoom.arenaDisconnectedUntil = [2]time.Time{}
				currentRoom.arenaResumeTokens = [2]string{}
			} else {
				snapshot, result = currentRoom.arenaGame.Step()
			}
			recordArenaReplaySnapshot(currentRoom, snapshot, result)
			if result != nil {
				currentRoom.arenaReplayChecked = true
				currentRoom.arenaReplayVerified = verifyArenaReplay(currentRoom, snapshot, result)
			}
			if snapshot.Tick%arenaSnapshotEvery == 0 || result != nil {
				snapshotPayload, _ := json.Marshal(snapshot)
				var resultPayload []byte
				if result != nil {
					resultPayload, _ = json.Marshal(result)
				}
				for _, sessionID := range currentRoom.order {
					client := s.sessions[sessionID]
					if client == nil {
						continue
					}
					deliveries = append(deliveries, delivery{client: client, version: protocol.Version3, kind: 15, payload: snapshotPayload})
					if result != nil {
						deliveries = append(deliveries, delivery{client: client, version: protocol.Version3, kind: 16, payload: resultPayload})
					}
				}
				for _, sessionID := range currentRoom.spectators {
					client := s.sessions[sessionID]
					if client == nil {
						continue
					}
					deliveries = append(deliveries, delivery{client: client, version: protocol.Version3, kind: 15, payload: snapshotPayload})
					if result != nil {
						deliveries = append(deliveries, delivery{client: client, version: protocol.Version3, kind: 16, payload: resultPayload})
					}
				}
			}
			if expired && len(currentRoom.members) == 0 {
				delete(s.rooms, roomID)
			}
		}
		if currentRoom.teamArenaGame != nil && currentRoom.teamArenaGame.Status() == "running" {
			now := time.Now()
			paused, expired := false, false
			for _, until := range currentRoom.teamArenaDisconnectedUntil {
				if until.IsZero() {
					continue
				}
				if now.Before(until) {
					paused = true
				} else {
					expired = true
				}
			}
			if paused && !expired {
				continue
			}
			var snapshot authoritativeArena.TeamSnapshot
			var result *authoritativeArena.TeamResult
			if expired {
				currentRoom.teamArenaGame.Abort()
				snapshot, result = currentRoom.teamArenaGame.Snapshot(), currentRoom.teamArenaGame.Result()
				currentRoom.teamArenaDisconnectedUntil = [4]time.Time{}
				currentRoom.teamArenaResumeTokens = [4]string{}
			} else {
				snapshot, result = currentRoom.teamArenaGame.Step()
			}
			recordTeamArenaReplaySnapshot(currentRoom, snapshot, result)
			if result != nil {
				currentRoom.teamArenaReplayChecked = true
				currentRoom.teamArenaReplayVerified = verifyTeamArenaReplay(currentRoom, snapshot, result)
			}
			if snapshot.Tick%arenaSnapshotEvery == 0 || result != nil {
				snapshotPayload, _ := json.Marshal(snapshot.Wire())
				var resultPayload []byte
				if result != nil {
					resultPayload, _ = json.Marshal(result)
				}
				for _, sessionID := range currentRoom.order {
					if client := s.sessions[sessionID]; client != nil {
						deliveries = append(deliveries, delivery{client: client, version: protocol.Version4, kind: 23, payload: snapshotPayload})
						if result != nil {
							deliveries = append(deliveries, delivery{client: client, version: protocol.Version4, kind: 24, payload: resultPayload})
						}
					}
				}
				for _, sessionID := range currentRoom.spectators {
					if viewer := s.sessions[sessionID]; viewer != nil {
						deliveries = append(deliveries, delivery{client: viewer, version: protocol.Version4, kind: 23, payload: snapshotPayload})
						if result != nil {
							deliveries = append(deliveries, delivery{client: viewer, version: protocol.Version4, kind: 24, payload: resultPayload})
						}
					}
				}
			}
			if expired && len(currentRoom.members) == 0 {
				delete(s.rooms, roomID)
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
	if frame.Version == protocol.Version4 {
		s.handleTeamArenaMessage(client, frame)
		return
	}
	s.writeError(client, frame.Version, "unsupported_version", "protocol version is not supported")
}

func (s *Server) handleLobbyMessage(client *clientSession, frame protocol.Frame) {
	switch frame.Kind {
	case 3:
		var request createRoomRequest
		if err := decodePayload(frame.Payload, &request); err != nil || (request.Visibility != "" && request.Visibility != "private" && request.Visibility != "public") {
			s.writeError(client, protocol.Version, "invalid_message", "create room visibility must be private or public")
			return
		}
		roomID, createErr := s.createRoom(client, request.Visibility == "public")
		if createErr != nil {
			s.writeError(client, protocol.Version, "room_limit", createErr.Error())
			return
		}
		payload, _ := json.Marshal(map[string]any{"room_id": roomID, "host": true, "member_count": 1})
		_ = client.write(protocol.Version, 5, payload)
	case 8:
		if err := decodePayload(frame.Payload, &struct{}{}); err != nil {
			s.writeError(client, protocol.Version, "invalid_message", "list public rooms payload must be an empty object")
			return
		}
		rooms, truncated := s.listPublicRooms()
		payload, _ := json.Marshal(map[string]any{"rooms": rooms, "truncated": truncated})
		_ = client.write(protocol.Version, 9, payload)
	case 10:
		if err := decodePayload(frame.Payload, &struct{}{}); err != nil {
			s.writeError(client, protocol.Version, "invalid_message", "matchmaking request must be an empty object")
			return
		}
		deliveries, err := s.joinMatchmaking(client)
		if err != nil {
			s.writeError(client, protocol.Version, "matchmaking_rejected", err.Error())
			return
		}
		s.deliver(deliveries)
	case 12:
		if err := decodePayload(frame.Payload, &struct{}{}); err != nil {
			s.writeError(client, protocol.Version, "invalid_message", "matchmaking cancellation must be an empty object")
			return
		}
		if err := s.cancelMatchmaking(client); err != nil {
			s.writeError(client, protocol.Version, "matchmaking_cancel_rejected", err.Error())
			return
		}
		payload, _ := json.Marshal(map[string]string{"status": "cancelled"})
		_ = client.write(protocol.Version, 11, payload)
	case 13:
		var request roomRequest
		if err := decodePayload(frame.Payload, &request); err != nil || request.RoomID == "" {
			s.writeError(client, protocol.Version, "invalid_message", "spectator join requires room_id")
			return
		}
		deliveries, _, err := s.joinSpectator(client, request.RoomID)
		if err != nil {
			s.writeError(client, protocol.Version, "spectator_join_rejected", err.Error())
			return
		}
		s.deliver(deliveries)
	case 15:
		var request arenaReplayRequest
		if err := decodePayload(frame.Payload, &request); err != nil || request.RoomID == "" || request.Start < 0 || (request.Stream != "frames" && request.Stream != "commands") {
			s.writeError(client, protocol.Version, "replay_request_invalid", "replay request requires a room ID, stream, and non-negative page index")
			return
		}
		manifest, page, commandPage, err := s.arenaReplayPage(client, request)
		if err != nil {
			s.writeError(client, protocol.Version, "replay_unavailable", err.Error())
			return
		}
		if manifest != nil {
			payload, _ := json.Marshal(manifest)
			if len(payload) > protocol.MaxPayload {
				s.writeError(client, protocol.Version, "replay_manifest_too_large", "replay manifest exceeds protocol frame limit")
				return
			}
			_ = client.write(protocol.Version, 16, payload)
		}
		if page != nil {
			payload, _ := json.Marshal(page)
			_ = client.write(protocol.Version, 17, payload)
			return
		}
		payload, _ := json.Marshal(commandPage)
		_ = client.write(protocol.Version, 18, payload)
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
		if memberCount >= 2 {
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

func (s *Server) joinSpectator(client *clientSession, roomID string) ([]delivery, int, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if client.roomID != "" {
		return nil, 0, errors.New("client already belongs to a room")
	}
	r := s.rooms[roomID]
	if r == nil || (r.arenaGame == nil || r.arenaGame.Status() != "running") && (r.teamArenaGame == nil || r.teamArenaGame.Status() != "running") {
		return nil, 0, errors.New("active arena room does not exist")
	}
	if len(r.members) >= maxRoomMembers {
		return nil, 0, errors.New("spectator limit reached")
	}
	r.members[client.id] = struct{}{}
	r.spectators = append(r.spectators, client.id)
	client.roomID = roomID
	ackPayload, _ := json.Marshal(map[string]any{"room_id": roomID, "role": "spectator", "spectator_count": len(r.spectators)})
	deliveries := []delivery{{client: client, version: protocol.Version, kind: 14, payload: ackPayload}}
	if r.teamArenaGame != nil && r.teamArenaGame.Status() == "running" {
		snapshotPayload, _ := json.Marshal(r.teamArenaGame.Snapshot().Wire())
		deliveries = append(deliveries, delivery{client: client, version: protocol.Version4, kind: 23, payload: snapshotPayload})
	} else {
		snapshotPayload, _ := json.Marshal(r.arenaGame.Snapshot())
		deliveries = append(deliveries, delivery{client: client, version: protocol.Version3, kind: 15, payload: snapshotPayload})
	}
	return deliveries, len(r.spectators), nil
}

func (s *Server) joinMatchmaking(client *clientSession) ([]delivery, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if client.roomID != "" {
		return nil, errors.New("client already belongs to a room")
	}
	for _, queuedID := range s.matchmakingQueue {
		if queuedID == client.id {
			payload, _ := json.Marshal(map[string]string{"status": "queued"})
			return []delivery{{client: client, version: protocol.Version, kind: 11, payload: payload}}, nil
		}
	}
	for len(s.matchmakingQueue) > 0 {
		waitingID := s.matchmakingQueue[0]
		waiting := s.sessions[waitingID]
		if waiting == nil || waiting.roomID != "" {
			s.matchmakingQueue = s.matchmakingQueue[1:]
			delete(s.matchmakingQueuedAt, waitingID)
			continue
		}
		if len(s.rooms) >= maxRooms {
			return nil, errors.New("room limit reached")
		}
		s.matchmakingQueue = s.matchmakingQueue[1:]
		s.nextRoom++
		roomID := fmt.Sprintf("room-%06d", s.nextRoom)
		r := &room{members: map[string]struct{}{waitingID: {}, client.id: {}}, order: []string{waitingID, client.id}, host: waitingID, public: false}
		s.rooms[roomID] = r
		waiting.roomID = roomID
		client.roomID = roomID
		firstPayload, _ := json.Marshal(map[string]any{"status": "matched", "room_id": roomID, "host": true, "member_count": 2})
		secondPayload, _ := json.Marshal(map[string]any{"status": "matched", "room_id": roomID, "host": false, "member_count": 2})
		return []delivery{
			{client: waiting, version: protocol.Version, kind: 11, payload: firstPayload},
			{client: client, version: protocol.Version, kind: 11, payload: secondPayload},
		}, nil
	}
	s.matchmakingQueue = append(s.matchmakingQueue, client.id)
	s.matchmakingQueuedAt[client.id] = time.Now()
	payload, _ := json.Marshal(map[string]string{"status": "queued"})
	return []delivery{{client: client, version: protocol.Version, kind: 11, payload: payload}}, nil
}

func (s *Server) cancelMatchmaking(client *clientSession) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	for index, queuedID := range s.matchmakingQueue {
		if queuedID == client.id {
			s.matchmakingQueue = append(s.matchmakingQueue[:index], s.matchmakingQueue[index+1:]...)
			delete(s.matchmakingQueuedAt, client.id)
			return nil
		}
	}
	return errors.New("client is not waiting in matchmaking")
}

func (s *Server) fillMatchmakingBotsLocked(now time.Time) []delivery {
	var deliveries []delivery
	for len(s.matchmakingQueue) > 0 {
		clientID := s.matchmakingQueue[0]
		client := s.sessions[clientID]
		queuedAt := s.matchmakingQueuedAt[clientID]
		if client == nil || client.roomID != "" || queuedAt.IsZero() {
			s.matchmakingQueue = s.matchmakingQueue[1:]
			delete(s.matchmakingQueuedAt, clientID)
			continue
		}
		if s.matchmakingBotFillDelay > 0 && now.Sub(queuedAt) < s.matchmakingBotFillDelay {
			break // FIFO: do not fill newer searches while an older one is waiting.
		}
		if len(s.rooms) >= maxRooms {
			break
		}
		seed, err := s.seedSource()
		if err != nil {
			break
		}
		s.nextRoom++
		roomID := fmt.Sprintf("room-%06d", s.nextRoom)
		botID := "awbot-" + roomID
		game, err := authoritativeArena.NewGame(seed, [2]string{clientID, botID}, [2]string{"ember_fox", "moss_badger"})
		if err != nil {
			break
		}
		token, err := randomID()
		if err != nil {
			break
		}
		matchRoom := &room{
			members:           map[string]struct{}{clientID: {}},
			order:             []string{clientID},
			host:              clientID,
			arenaGame:         game,
			arenaBotSlots:     [2]bool{false, true},
			arenaBotSessions:  [2]string{"", botID},
			arenaResumeTokens: [2]string{token, ""},
		}
		recordArenaReplaySnapshot(matchRoom, game.Snapshot(), nil)
		s.rooms[roomID] = matchRoom
		client.roomID = roomID
		s.matchmakingQueue = s.matchmakingQueue[1:]
		delete(s.matchmakingQueuedAt, clientID)
		matchedPayload, _ := json.Marshal(map[string]any{"status": "matched", "room_id": roomID, "host": true, "member_count": 2})
		startPayload, _ := json.Marshal(map[string]any{"rules_version": authoritativeArena.RulesVersion, "player_slot": 0, "reconnect_token": token, "snapshot": game.Snapshot()})
		deliveries = append(deliveries,
			delivery{client: client, version: protocol.Version, kind: 11, payload: matchedPayload},
			delivery{client: client, version: protocol.Version3, kind: 13, payload: startPayload},
		)
	}
	return deliveries
}

func (s *Server) queueArenaBotInputs(currentRoom *room) {
	if currentRoom.arenaGame == nil || currentRoom.arenaGame.Status() != "running" {
		return
	}
	snapshot := currentRoom.arenaGame.Snapshot()
	for slot, isBot := range currentRoom.arenaBotSlots {
		if !isBot || currentRoom.arenaBotSessions[slot] == "" {
			continue
		}
		input := authoritativeArena.Input{InputID: snapshot.InputIDs[slot] + 1, Action: chooseArenaBotAction(snapshot, slot)}
		_ = currentRoom.arenaGame.QueueInput(currentRoom.arenaBotSessions[slot], input)
	}
}

func recordArenaReplaySnapshot(currentRoom *room, snapshot authoritativeArena.Snapshot, result *authoritativeArena.Result) {
	if currentRoom == nil || (snapshot.Tick%arenaReplaySnapshotEvery != 0 && result == nil) {
		return
	}
	if count := len(currentRoom.arenaReplaySnapshots); count > 0 && currentRoom.arenaReplaySnapshots[count-1].Tick == snapshot.Tick {
		currentRoom.arenaReplaySnapshots[count-1] = snapshot
		return
	}
	currentRoom.arenaReplaySnapshots = append(currentRoom.arenaReplaySnapshots, snapshot)
}

func verifyArenaReplay(currentRoom *room, final authoritativeArena.Snapshot, result *authoritativeArena.Result) bool {
	if currentRoom == nil || currentRoom.arenaGame == nil || result == nil || result.Tick != final.Tick || result.StateHash != final.StateHash {
		return false
	}
	seed, creatureIDs, commands := currentRoom.arenaGame.ReplayData()
	replayed, err := authoritativeArena.ReplayWithAbort(seed, [2]string{"replay-slot-0", "replay-slot-1"}, creatureIDs, commands, final.Tick, result.Outcome == "aborted")
	return err == nil && replayed == final
}

func (s *Server) arenaReplayPage(client *clientSession, request arenaReplayRequest) (*arenaReplayManifest, *arenaReplayPage, *arenaReplayCommandPage, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	currentRoom := s.rooms[request.RoomID]
	if currentRoom == nil || client.roomID != request.RoomID {
		return nil, nil, nil, errors.New("client is not a member of the replay room")
	}
	if _, member := currentRoom.members[client.id]; !member {
		return nil, nil, nil, errors.New("client is not a member of the replay room")
	}
	if currentRoom.arenaGame == nil {
		return nil, nil, nil, errors.New("a verified completed arena replay is not available")
	}
	result := currentRoom.arenaGame.Result()
	if result == nil || !currentRoom.arenaReplayChecked || !currentRoom.arenaReplayVerified {
		return nil, nil, nil, errors.New("a verified completed arena replay is not available")
	}
	if request.Start < 0 {
		return nil, nil, nil, errors.New("replay page index is out of range")
	}
	manifest := (*arenaReplayManifest)(nil)
	if request.Stream == "frames" && request.Start == 0 {
		seed, _, commands := currentRoom.arenaGame.ReplayData()
		manifest = &arenaReplayManifest{
			ReplayVersion: 1,
			RoomID:        request.RoomID,
			RulesVersion:  authoritativeArena.RulesVersion,
			Seed:          fmt.Sprintf("%016x", seed),
			FinalTick:     result.Tick,
			Outcome:       result.Outcome,
			WinnerSlot:    result.WinnerSlot,
			StateHash:     result.StateHash,
			FrameRate:     authoritativeArena.TickRate / arenaReplaySnapshotEvery,
			FrameCount:    len(currentRoom.arenaReplaySnapshots),
			CommandCount:  len(commands),
			Verified:      true,
		}
	}
	if request.Stream == "frames" {
		if request.Start >= len(currentRoom.arenaReplaySnapshots) {
			return nil, nil, nil, errors.New("replay frame page index is out of range")
		}
		page := &arenaReplayPage{RoomID: request.RoomID, Start: request.Start, Total: len(currentRoom.arenaReplaySnapshots)}
		for index := request.Start; index < len(currentRoom.arenaReplaySnapshots); index++ {
			page.Frames = append(page.Frames, currentRoom.arenaReplaySnapshots[index])
			encoded, err := json.Marshal(page)
			if err != nil {
				return nil, nil, nil, err
			}
			if len(encoded) > protocol.MaxPayload {
				page.Frames = page.Frames[:len(page.Frames)-1]
				break
			}
		}
		if len(page.Frames) == 0 {
			return nil, nil, nil, errors.New("arena replay snapshot exceeds frame size limit")
		}
		return manifest, page, nil, nil
	}
	if request.Stream != "commands" {
		return nil, nil, nil, errors.New("replay stream must be frames or commands")
	}
	commands := currentRoom.arenaGame.Commands()
	if request.Start > len(commands) || (request.Start == len(commands) && len(commands) > 0) {
		return nil, nil, nil, errors.New("replay command page index is out of range")
	}
	page := &arenaReplayCommandPage{RoomID: request.RoomID, Start: request.Start, Total: len(commands)}
	for index := request.Start; index < len(commands); index++ {
		page.Commands = append(page.Commands, commands[index])
		encoded, err := json.Marshal(page)
		if err != nil {
			return nil, nil, nil, err
		}
		if len(encoded) > protocol.MaxPayload {
			page.Commands = page.Commands[:len(page.Commands)-1]
			break
		}
	}
	if len(commands) > 0 && len(page.Commands) == 0 {
		return nil, nil, nil, errors.New("arena replay command exceeds frame size limit")
	}
	return nil, nil, page, nil
}

func chooseArenaBotAction(snapshot authoritativeArena.Snapshot, slot int) string {
	if slot < 0 || slot >= len(snapshot.Fighters) || snapshot.Status != "running" {
		return "wait"
	}
	self := snapshot.Fighters[slot]
	opponent := snapshot.Fighters[1-slot]
	if self.HP <= 0 || opponent.HP <= 0 {
		return "wait"
	}
	dx := opponent.X - self.X
	if dx < 0 {
		dx = -dx
	}
	dy := opponent.Y - self.Y
	if dy < 0 {
		dy = -dy
	}
	if dx > 125_000 {
		if self.DashCooldown == 0 {
			return "dash"
		}
		if opponent.X > self.X {
			return "east"
		}
		return "west"
	}
	if dy > 42_000 {
		if opponent.Y > self.Y {
			return "south"
		}
		return "north"
	}
	if self.Energy >= authoritativeArena.SpecialCost && self.SpecialCooldown == 0 {
		return "special"
	}
	return "heavy"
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
	case 13:
		var resume roomRequest
		if err := decodePayload(frame.Payload, &resume); err != nil || resume.RoomID == "" || len(resume.ReconnectToken) != 32 {
			s.writeError(client, protocol.Version2, "resume_rejected", "active resume requires a room ID and reconnect token")
			return
		}
		deliveries, err := s.resumeActiveGame(client, resume)
		if err != nil {
			s.writeError(client, protocol.Version2, "resume_rejected", err.Error())
			return
		}
		s.deliver(deliveries)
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
	case 18:
		var request roomRequest
		if err := decodePayload(frame.Payload, &request); err != nil || request.RoomID == "" || len(request.ReconnectToken) != 32 {
			s.writeError(client, protocol.Version3, "resume_rejected", "arena resume requires a room ID and reconnect token")
			return
		}
		deliveries, err := s.resumeArena(client, request)
		if err != nil {
			s.writeError(client, protocol.Version3, "resume_rejected", err.Error())
			return
		}
		s.deliver(deliveries)
	default:
		s.writeError(client, protocol.Version3, "unsupported_operation", "message is not supported by the arena server")
	}
}

func (s *Server) handleTeamArenaMessage(client *clientSession, frame protocol.Frame) {
	switch frame.Kind {
	case 20:
		if err := protocol.ValidateTeamArenaStart(frame.Payload); err != nil {
			s.writeError(client, protocol.Version4, "invalid_start", "team arena start payload must be an empty object")
			return
		}
		deliveries, err := s.startTeamArena(client)
		if err != nil {
			s.writeError(client, protocol.Version4, "start_rejected", err.Error())
			return
		}
		s.deliver(deliveries)
	case 22:
		input, err := protocol.DecodeTeamArenaInput(frame.Payload)
		if err != nil {
			s.writeError(client, protocol.Version4, "invalid_input", "team arena input schema is invalid")
			return
		}
		if err := s.queueTeamArenaInput(client, authoritativeArena.Input{InputID: input.InputID, Action: input.Action}); err != nil {
			s.writeError(client, protocol.Version4, "input_rejected", err.Error())
		}
	case 25:
		var request roomRequest
		if err := decodePayload(frame.Payload, &request); err != nil || request.RoomID == "" || len(request.ReconnectToken) != 32 {
			s.writeError(client, protocol.Version4, "resume_rejected", "team arena resume requires a room ID and reconnect token")
			return
		}
		deliveries, err := s.resumeTeamArena(client, request)
		if err != nil {
			s.writeError(client, protocol.Version4, "resume_rejected", err.Error())
			return
		}
		s.deliver(deliveries)
	default:
		s.writeError(client, protocol.Version4, "unsupported_operation", "message is not supported by the team arena server")
	}
}

func (s *Server) createRoom(client *clientSession, public bool) (string, error) {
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
	s.rooms[roomID] = &room{members: map[string]struct{}{client.id: {}}, order: []string{client.id}, host: client.id, public: public}
	client.roomID = roomID
	return roomID, nil
}

func (s *Server) listPublicRooms() ([]publicRoomSummary, bool) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rooms := make([]publicRoomSummary, 0, maxPublicRoomsPage)
	for roomID, current := range s.rooms {
		if !current.public || len(current.members) >= 2 || current.game != nil || current.arenaGame != nil || current.teamArenaGame != nil {
			continue
		}
		rooms = append(rooms, publicRoomSummary{RoomID: roomID, MemberCount: len(current.members)})
	}
	sort.Slice(rooms, func(i, j int) bool { return rooms[i].RoomID < rooms[j].RoomID })
	truncated := len(rooms) > maxPublicRoomsPage
	if truncated {
		rooms = rooms[:maxPublicRoomsPage]
	}
	return rooms, truncated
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
	if r.game != nil || r.arenaGame != nil || r.teamArenaGame != nil {
		return 0, errors.New("room match already started")
	}
	if len(r.members) >= 4 {
		return 0, errors.New("room is full; team arena rooms accept up to four players")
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
	if r == nil || r.host != client.id || len(r.order) != 2 || r.game != nil || r.arenaGame != nil || r.teamArenaGame != nil {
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
	if r == nil || r.host != client.id || len(r.order) != 2 || r.game != nil || r.arenaGame != nil || r.teamArenaGame != nil {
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
	recordArenaReplaySnapshot(r, snapshot, nil)
	var deliveries []delivery
	for slot, sessionID := range r.order {
		if participant := s.sessions[sessionID]; participant != nil {
			reconnectToken, tokenErr := randomID()
			if tokenErr != nil {
				return nil, tokenErr
			}
			r.arenaResumeTokens[slot] = reconnectToken
			payload, marshalErr := json.Marshal(map[string]any{"rules_version": authoritativeArena.RulesVersion, "player_slot": slot, "reconnect_token": reconnectToken, "snapshot": snapshot})
			if marshalErr != nil {
				return nil, marshalErr
			}
			deliveries = append(deliveries, delivery{client: participant, version: protocol.Version3, kind: 13, payload: payload})
		}
	}
	return deliveries, nil
}

func (s *Server) startTeamArena(client *clientSession) ([]delivery, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	r := s.rooms[client.roomID]
	if r == nil || r.host != client.id || len(r.order) != 4 || r.game != nil || r.arenaGame != nil || r.teamArenaGame != nil {
		return nil, errors.New("only the host can start a full, idle four-player team arena room")
	}
	seed, err := s.seedSource()
	if err != nil {
		return nil, err
	}
	sessions := [4]string{}
	for slot := range sessions {
		sessions[slot] = r.order[slot]
	}
	creatures := [4]string{"ember_fox", "moss_badger", "river_otter", "amber_beetle"}
	game, err := authoritativeArena.NewTeamGame(seed, sessions, creatures)
	if err != nil {
		return nil, err
	}
	tokens := [4]string{}
	for slot := range tokens {
		tokens[slot], err = randomID()
		if err != nil {
			return nil, err
		}
	}
	r.teamArenaGame = game
	r.teamArenaResumeTokens = tokens
	snapshot := game.Snapshot()
	recordTeamArenaReplaySnapshot(r, snapshot, nil)
	snapshotPayload, err := json.Marshal(snapshot.Wire())
	if err != nil {
		return nil, err
	}
	var deliveries []delivery
	for slot, sessionID := range r.order {
		if participant := s.sessions[sessionID]; participant != nil {
			payload, marshalErr := json.Marshal(map[string]any{"rules_version": authoritativeArena.TeamRulesVersion, "player_slot": slot, "team": slot / 2, "reconnect_token": tokens[slot], "snapshot": snapshot.Wire()})
			if marshalErr != nil {
				return nil, marshalErr
			}
			deliveries = append(deliveries, delivery{client: participant, version: protocol.Version4, kind: 21, payload: payload})
			deliveries = append(deliveries, delivery{client: participant, version: protocol.Version4, kind: 23, payload: snapshotPayload})
		}
	}
	return deliveries, nil
}

func (s *Server) queueTeamArenaInput(client *clientSession, input authoritativeArena.Input) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	r := s.rooms[client.roomID]
	if r == nil || r.teamArenaGame == nil {
		return errors.New("client has no active team arena match")
	}
	return r.teamArenaGame.QueueInput(client.id, input)
}

func (s *Server) resumeTeamArena(client *clientSession, request roomRequest) ([]delivery, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if client.roomID != "" {
		return nil, errors.New("session already belongs to a room")
	}
	r := s.rooms[request.RoomID]
	if r == nil || r.teamArenaGame == nil || r.teamArenaGame.Status() != "running" {
		return nil, errors.New("team arena match is not available for reconnect")
	}
	for slot, expected := range r.teamArenaResumeTokens {
		if expected == "" || len(expected) != len(request.ReconnectToken) || subtle.ConstantTimeCompare([]byte(expected), []byte(request.ReconnectToken)) != 1 {
			continue
		}
		previousID := r.order[slot]
		deadline := r.teamArenaDisconnectedUntil[slot]
		if deadline.IsZero() {
			previous := s.sessions[previousID]
			if previous == nil || previous == client {
				return nil, errors.New("team arena reconnect window is not active")
			}
			delete(r.members, previousID)
			previous.roomID = ""
		} else if !time.Now().Before(deadline) {
			return nil, errors.New("team arena reconnect window expired")
		}
		nextToken, err := randomID()
		if err != nil {
			return nil, err
		}
		if err := r.teamArenaGame.RebindSession(previousID, client.id); err != nil {
			return nil, err
		}
		r.order[slot] = client.id
		if r.host == previousID {
			r.host = client.id
		}
		client.roomID = request.RoomID
		r.members[client.id] = struct{}{}
		r.teamArenaDisconnectedUntil[slot] = time.Time{}
		r.teamArenaResumeTokens[slot] = nextToken
		snapshot := r.teamArenaGame.Snapshot()
		resumePayload, err := json.Marshal(map[string]any{"rules_version": authoritativeArena.TeamRulesVersion, "player_slot": slot, "team": slot / 2, "reconnect_token": nextToken, "snapshot": snapshot.Wire()})
		if err != nil {
			return nil, err
		}
		snapshotPayload, err := json.Marshal(snapshot.Wire())
		if err != nil {
			return nil, err
		}
		deliveries := []delivery{{client: client, version: protocol.Version4, kind: 21, payload: resumePayload}}
		for otherSlot, sessionID := range r.order {
			if otherSlot == slot {
				continue
			}
			if other := s.sessions[sessionID]; other != nil {
				deliveries = append(deliveries, delivery{client: other, version: protocol.Version4, kind: 23, payload: snapshotPayload})
			}
		}
		for _, sessionID := range r.spectators {
			if viewer := s.sessions[sessionID]; viewer != nil {
				deliveries = append(deliveries, delivery{client: viewer, version: protocol.Version4, kind: 23, payload: snapshotPayload})
			}
		}
		return deliveries, nil
	}
	return nil, errors.New("team arena reconnect token is invalid, expired, or already used")
}

func recordTeamArenaReplaySnapshot(r *room, snapshot authoritativeArena.TeamSnapshot, result *authoritativeArena.TeamResult) {
	if r == nil || (snapshot.Tick%arenaReplaySnapshotEvery != 0 && result == nil) {
		return
	}
	if n := len(r.teamArenaReplaySnapshots); n > 0 && r.teamArenaReplaySnapshots[n-1].Tick == snapshot.Tick {
		r.teamArenaReplaySnapshots[n-1] = snapshot
		return
	}
	r.teamArenaReplaySnapshots = append(r.teamArenaReplaySnapshots, snapshot)
}

func verifyTeamArenaReplay(r *room, final authoritativeArena.TeamSnapshot, result *authoritativeArena.TeamResult) bool {
	if r == nil || r.teamArenaGame == nil || result == nil || result.Tick != final.Tick || result.StateHash != final.StateHash {
		return false
	}
	seed, creatures, commands := r.teamArenaGame.ReplayData()
	replayed, err := authoritativeArena.TeamReplayWithAbort(seed, [4]string{"replay-0", "replay-1", "replay-2", "replay-3"}, creatures, commands, final.Tick, result.Outcome == "aborted")
	return err == nil && replayed == final
}

func (s *Server) resumeArena(client *clientSession, request roomRequest) ([]delivery, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if client.roomID != "" {
		return nil, errors.New("session already belongs to a room")
	}
	r := s.rooms[request.RoomID]
	if r == nil || r.arenaGame == nil || r.arenaGame.Status() != "running" {
		return nil, errors.New("arena match is not available for reconnect")
	}
	for slot, expected := range r.arenaResumeTokens {
		if expected == "" || len(expected) != len(request.ReconnectToken) || subtle.ConstantTimeCompare([]byte(expected), []byte(request.ReconnectToken)) != 1 {
			continue
		}
		previousID := r.order[slot]
		deadline := r.arenaDisconnectedUntil[slot]
		if deadline.IsZero() {
			previousSession := s.sessions[previousID]
			if previousSession == nil || previousSession == client {
				return nil, errors.New("arena reconnect window is not active")
			}
			delete(r.members, previousID)
			previousSession.roomID = ""
		} else if !time.Now().Before(deadline) {
			return nil, errors.New("arena reconnect window expired")
		}
		nextToken, err := randomID()
		if err != nil {
			return nil, err
		}
		if err := r.arenaGame.RebindSession(previousID, client.id); err != nil {
			return nil, err
		}
		r.order[slot] = client.id
		if r.host == previousID {
			r.host = client.id
		}
		client.roomID = request.RoomID
		r.members[client.id] = struct{}{}
		r.arenaDisconnectedUntil[slot] = time.Time{}
		r.arenaResumeTokens[slot] = nextToken
		snapshot := r.arenaGame.Snapshot()
		resumePayload, err := json.Marshal(map[string]any{"rules_version": authoritativeArena.RulesVersion, "player_slot": slot, "reconnect_token": nextToken, "snapshot": snapshot})
		if err != nil {
			return nil, err
		}
		deliveries := []delivery{{client: client, version: protocol.Version3, kind: 19, payload: resumePayload}}
		snapshotPayload, err := json.Marshal(snapshot)
		if err != nil {
			return nil, err
		}
		for otherSlot, sessionID := range r.order {
			if otherSlot == slot {
				continue
			}
			if other := s.sessions[sessionID]; other != nil {
				deliveries = append(deliveries, delivery{client: other, version: protocol.Version3, kind: 15, payload: snapshotPayload})
			}
		}
		for _, sessionID := range r.spectators {
			if viewer := s.sessions[sessionID]; viewer != nil {
				deliveries = append(deliveries, delivery{client: viewer, version: protocol.Version3, kind: 15, payload: snapshotPayload})
			}
		}
		return deliveries, nil
	}
	return nil, errors.New("arena reconnect token is invalid, expired, or already used")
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

func (s *Server) resumeActiveGame(client *clientSession, request roomRequest) ([]delivery, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if client.roomID != "" {
		return nil, errors.New("session already belongs to a room")
	}
	r := s.rooms[request.RoomID]
	if r == nil || r.game == nil || r.game.Status() != "running" {
		return nil, errors.New("active cooperative match is not available")
	}
	for slot, expected := range r.resumeTokens {
		if expected == "" || len(expected) != len(request.ReconnectToken) || subtle.ConstantTimeCompare([]byte(expected), []byte(request.ReconnectToken)) != 1 {
			continue
		}
		deadline := r.coopDisconnectedUntil[slot]
		if deadline.IsZero() || !time.Now().Before(deadline) {
			return nil, errors.New("cooperative reconnect window is inactive or expired")
		}
		previousID := r.order[slot]
		nextToken, err := randomID()
		if err != nil {
			return nil, err
		}
		if err := r.game.RebindSession(previousID, client.id); err != nil {
			return nil, err
		}
		r.order[slot] = client.id
		if r.host == previousID {
			r.host = client.id
		}
		client.roomID = request.RoomID
		r.members[client.id] = struct{}{}
		r.coopDisconnectedUntil[slot] = time.Time{}
		r.resumeTokens[slot] = nextToken
		snapshot := r.game.Snapshot()
		resumePayload, err := json.Marshal(map[string]any{"rules_version": cooperative.RulesVersion, "player_slot": slot, "reconnect_token": nextToken, "snapshot": snapshot})
		if err != nil {
			return nil, err
		}
		deliveries := []delivery{{client: client, version: protocol.Version2, kind: 14, payload: resumePayload}}
		snapshotPayload, err := json.Marshal(snapshot)
		if err != nil {
			return nil, err
		}
		for otherSlot, sessionID := range r.order {
			if otherSlot != slot {
				if other := s.sessions[sessionID]; other != nil {
					deliveries = append(deliveries, delivery{client: other, version: protocol.Version2, kind: 10, payload: snapshotPayload})
				}
			}
		}
		return deliveries, nil
	}
	return nil, errors.New("cooperative reconnect token is invalid or already used")
}

func cooperativeDisconnectState(deadlines [2]time.Time, now time.Time) (paused, expired bool) {
	for _, until := range deadlines {
		if until.IsZero() {
			continue
		}
		if now.Before(until) {
			paused = true
		} else {
			expired = true
		}
	}
	return paused, expired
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
	for index, queuedID := range s.matchmakingQueue {
		if queuedID == client.id {
			s.matchmakingQueue = append(s.matchmakingQueue[:index], s.matchmakingQueue[index+1:]...)
			delete(s.matchmakingQueuedAt, client.id)
			break
		}
	}
	r := s.rooms[client.roomID]
	if r == nil {
		s.mu.Unlock()
		return
	}
	delete(r.members, client.id)
	for index, spectatorID := range r.spectators {
		if spectatorID != client.id {
			continue
		}
		r.spectators = append(r.spectators[:index], r.spectators[index+1:]...)
		if len(r.members) == 0 {
			delete(s.rooms, client.roomID)
		}
		s.mu.Unlock()
		return
	}
	if r.arenaGame != nil && r.arenaGame.Status() == "running" {
		for slot, sessionID := range r.order {
			if sessionID != client.id || r.arenaResumeTokens[slot] == "" {
				continue
			}
			r.arenaDisconnectedUntil[slot] = time.Now().Add(s.arenaReconnectGrace)
			var deliveries []delivery
			payload, _ := json.Marshal(wireError{Code: "opponent_disconnected", Message: "match paused while the player reconnects"})
			for otherSlot, otherID := range r.order {
				if otherSlot != slot {
					if other := s.sessions[otherID]; other != nil {
						deliveries = append(deliveries, delivery{client: other, version: protocol.Version3, kind: 17, payload: payload})
					}
				}
			}
			for _, spectatorID := range r.spectators {
				if viewer := s.sessions[spectatorID]; viewer != nil {
					deliveries = append(deliveries, delivery{client: viewer, version: protocol.Version3, kind: 17, payload: payload})
				}
			}
			s.mu.Unlock()
			s.deliver(deliveries)
			return
		}
	}
	if r.teamArenaGame != nil && r.teamArenaGame.Status() == "running" {
		for slot, sessionID := range r.order {
			if sessionID != client.id || r.teamArenaResumeTokens[slot] == "" {
				continue
			}
			r.teamArenaDisconnectedUntil[slot] = time.Now().Add(s.arenaReconnectGrace)
			var deliveries []delivery
			payload, _ := json.Marshal(wireError{Code: "teammate_disconnected", Message: "team arena paused while a player reconnects"})
			for otherSlot, otherID := range r.order {
				if otherSlot != slot {
					if other := s.sessions[otherID]; other != nil {
						deliveries = append(deliveries, delivery{client: other, version: protocol.Version4, kind: 26, payload: payload})
					}
				}
			}
			for _, spectatorID := range r.spectators {
				if viewer := s.sessions[spectatorID]; viewer != nil {
					deliveries = append(deliveries, delivery{client: viewer, version: protocol.Version4, kind: 26, payload: payload})
				}
			}
			s.mu.Unlock()
			s.deliver(deliveries)
			return
		}
	}
	if r.game != nil && r.game.Status() == "running" {
		for slot, sessionID := range r.order {
			if sessionID != client.id || r.resumeTokens[slot] == "" {
				continue
			}
			r.coopDisconnectedUntil[slot] = time.Now().Add(s.coopReconnectGrace)
			var deliveries []delivery
			payload, _ := json.Marshal(wireError{Code: "opponent_disconnected", Message: "co-op paused while the player reconnects"})
			for otherSlot, otherID := range r.order {
				if otherSlot != slot {
					if other := s.sessions[otherID]; other != nil {
						deliveries = append(deliveries, delivery{client: other, version: protocol.Version2, kind: 6, payload: payload})
					}
				}
			}
			s.mu.Unlock()
			s.deliver(deliveries)
			return
		}
	}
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
	if r.teamArenaGame != nil && r.teamArenaGame.Status() == "running" {
		r.teamArenaGame.Abort()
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
	if r.teamArenaGame != nil {
		if result := r.teamArenaGame.Result(); result != nil {
			payload, _ := json.Marshal(result)
			for _, sessionID := range r.order {
				if participant := s.sessions[sessionID]; participant != nil {
					deliveries = append(deliveries, delivery{client: participant, version: protocol.Version4, kind: 24, payload: payload})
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
	} else if version == protocol.Version4 {
		kind = 26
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
