package lobby

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"anima-wilds/server/internal/protocol"
	"github.com/coder/websocket"
)

func TestLoopbackCreateJoinAndRejectUnknownRoom(t *testing.T) {
	httpServer := httptest.NewServer(NewHandler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"

	host := dialAndHello(t, url, "host-1")
	defer host.CloseNow()
	roomReady := sendAndRead(t, host, protocol.Frame{Version: 1, Kind: 3, Sequence: 2, Payload: []byte("{}")})
	if roomReady.Kind != 5 {
		t.Fatalf("create response kind = %d, want RoomReady", roomReady.Kind)
	}
	var created struct {
		RoomID string `json:"room_id"`
		Host   bool   `json:"host"`
		Count  int    `json:"member_count"`
	}
	if err := json.Unmarshal(roomReady.Payload, &created); err != nil {
		t.Fatal(err)
	}
	if created.RoomID != "room-000001" || !created.Host || created.Count != 1 {
		t.Fatalf("unexpected room creation: %+v", created)
	}

	guest := dialAndHello(t, url, "guest-1")
	defer guest.CloseNow()
	joinPayload, _ := json.Marshal(map[string]string{"room_id": created.RoomID})
	joined := sendAndRead(t, guest, protocol.Frame{Version: 1, Kind: 4, Sequence: 2, Payload: joinPayload})
	var joinedRoom struct {
		RoomID string `json:"room_id"`
		Host   bool   `json:"host"`
		Count  int    `json:"member_count"`
	}
	if err := json.Unmarshal(joined.Payload, &joinedRoom); err != nil {
		t.Fatal(err)
	}
	if joined.Kind != 5 || joinedRoom.RoomID != created.RoomID || joinedRoom.Host || joinedRoom.Count != 2 {
		t.Fatalf("unexpected join response: kind=%d body=%+v", joined.Kind, joinedRoom)
	}
	missingPayload, _ := json.Marshal(map[string]string{"room_id": "room-missing"})
	failed := sendAndRead(t, guest, protocol.Frame{Version: 1, Kind: 4, Sequence: 3, Payload: missingPayload})
	if failed.Kind != 6 || !strings.Contains(string(failed.Payload), "join_failed") {
		t.Fatalf("missing room should return typed Error, got %#v", failed)
	}
}

func TestLocalProcessShutdownRequiresToken(t *testing.T) {
	server := NewServer("secret-token")
	httpServer := httptest.NewServer(server.Handler())
	defer httpServer.Close()
	unauthorized, err := http.Post(httpServer.URL+"/shutdown", "text/plain", nil)
	if err != nil {
		t.Fatal(err)
	}
	unauthorized.Body.Close()
	if unauthorized.StatusCode != 403 {
		t.Fatalf("unauthorized shutdown status = %d, want 403", unauthorized.StatusCode)
	}
	request, err := http.NewRequest(http.MethodPost, httpServer.URL+"/shutdown", nil)
	if err != nil {
		t.Fatal(err)
	}
	request.Header.Set("Authorization", "Bearer secret-token")
	response, err := http.DefaultClient.Do(request)
	if err != nil {
		t.Fatal(err)
	}
	response.Body.Close()
	if response.StatusCode != 202 {
		t.Fatalf("authorized shutdown status = %d, want 202", response.StatusCode)
	}
	select {
	case <-server.ShutdownRequested():
	case <-time.After(time.Second):
		t.Fatal("authorized shutdown request did not notify the process lifecycle")
	}
}

func TestSequenceReplayClosesConnection(t *testing.T) {
	httpServer := httptest.NewServer(NewHandler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	conn := dialAndHello(t, url, "client-2")
	defer conn.CloseNow()
	frame, _ := (protocol.Frame{Version: 1, Kind: 3, Sequence: 1, Payload: []byte("{}")}).MarshalBinary()
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	if err := conn.Write(ctx, websocket.MessageBinary, frame); err != nil {
		t.Fatal(err)
	}
	_, _, err := conn.Read(ctx)
	if err == nil {
		t.Fatal("replayed sequence should close connection without a response")
	}
}

func TestListenAllowsLoopbackAndRejectsWildcard(t *testing.T) {
	listener, err := Listen("127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	_ = listener.Close()
	if listener, err = Listen("0.0.0.0:0"); err == nil {
		_ = listener.Close()
		t.Fatal("wildcard bind must be rejected")
	}
}

func TestRejectsMalformedHelloAndCapsConnections(t *testing.T) {
	httpServer := httptest.NewServer(NewHandler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	conn, _, err := websocket.Dial(context.Background(), url, nil)
	if err != nil {
		t.Fatal(err)
	}
	badHello, _ := json.Marshal(map[string]string{"client_id": "bad id", "nonce": "test-nonce-01234567"})
	response := sendAndRead(t, conn, protocol.Frame{Version: 1, Kind: 1, Sequence: 1, Payload: badHello})
	_ = conn.CloseNow()
	if response.Kind != 6 || !strings.Contains(string(response.Payload), "invalid_hello") {
		t.Fatalf("malformed hello should be rejected: %#v", response)
	}

	connections := make([]*websocket.Conn, 0, maxConnections)
	for range maxConnections {
		open, _, err := websocket.Dial(context.Background(), url, nil)
		if err != nil {
			t.Fatal(err)
		}
		connections = append(connections, open)
	}
	t.Cleanup(func() {
		for _, open := range connections {
			_ = open.CloseNow()
		}
	})
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	_, deniedResponse, dialErr := websocket.Dial(ctx, url, nil)
	if dialErr == nil || deniedResponse == nil || deniedResponse.StatusCode != 503 {
		t.Fatalf("connection %d should receive HTTP 503, response=%v err=%v", maxConnections+1, deniedResponse, dialErr)
	}
}

func TestAuthoritativeCoopStartInputSnapshotAndDisconnectResult(t *testing.T) {
	gameServer := NewServer()
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host := dialAndHello(t, url, "coop-host")
	defer host.CloseNow()
	created := sendAndRead(t, host, protocol.Frame{Version: 1, Kind: 3, Sequence: 2, Payload: []byte("{}")})
	var roomInfo struct {
		RoomID string `json:"room_id"`
	}
	if err := json.Unmarshal(created.Payload, &roomInfo); err != nil {
		t.Fatal(err)
	}
	guest := dialAndHello(t, url, "coop-guest")
	defer guest.CloseNow()
	joinPayload, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID})
	sendAndRead(t, guest, protocol.Frame{Version: 1, Kind: 4, Sequence: 2, Payload: joinPayload})
	start, _ := (protocol.Frame{Version: protocol.Version2, Kind: 8, Sequence: 3, Payload: []byte("{}")}).MarshalBinary()
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	if err := host.Write(ctx, websocket.MessageBinary, start); err != nil {
		t.Fatal(err)
	}
	hostStart := readFrame(t, host)
	guestStart := readFrame(t, guest)
	if hostStart.Version != protocol.Version2 || hostStart.Kind != 8 || guestStart.Kind != 8 {
		t.Fatalf("both sessions should receive versioned Start, host=%+v guest=%+v", hostStart, guestStart)
	}
	var started struct {
		PlayerSlot int `json:"player_slot"`
		Snapshot   struct {
			Seed string `json:"seed"`
		} `json:"snapshot"`
	}
	if err := json.Unmarshal(hostStart.Payload, &started); err != nil {
		t.Fatal(err)
	}
	if started.PlayerSlot != 0 || len(started.Snapshot.Seed) != 16 {
		t.Fatalf("host Start must include authoritative seed and slot: %+v", started)
	}
	badInput, _ := json.Marshal(map[string]any{"input_id": 1, "action": "teleport"})
	badResponse := sendAndRead(t, host, protocol.Frame{Version: protocol.Version2, Kind: 9, Sequence: 4, Payload: badInput})
	if badResponse.Version != protocol.Version2 || badResponse.Kind != 6 {
		t.Fatalf("invalid command should be rejected: %+v", badResponse)
	}
	hostInput, _ := json.Marshal(map[string]any{"input_id": 1, "action": "east"})
	guestInput, _ := json.Marshal(map[string]any{"input_id": 1, "action": "west"})
	for conn, payload := range map[*websocket.Conn][]byte{host: hostInput, guest: guestInput} {
		frame, _ := (protocol.Frame{Version: protocol.Version2, Kind: 9, Sequence: 5, Payload: payload}).MarshalBinary()
		if conn == guest {
			frame, _ = (protocol.Frame{Version: protocol.Version2, Kind: 9, Sequence: 3, Payload: payload}).MarshalBinary()
		}
		if err := conn.Write(ctx, websocket.MessageBinary, frame); err != nil {
			t.Fatal(err)
		}
	}
	inputDeadline := time.Now().Add(time.Second)
	for time.Now().Before(inputDeadline) {
		gameServer.mu.Lock()
		game := gameServer.rooms[roomInfo.RoomID].game
		bothInputsQueued := game.Snapshot().InputIDs == [2]uint32{1, 1}
		gameServer.mu.Unlock()
		if bothInputsQueued {
			break
		}
		time.Sleep(time.Millisecond)
	}
	for range 6 {
		gameServer.TickOnce()
	}
	hostSnapshot := readFrame(t, host)
	guestSnapshot := readFrame(t, guest)
	if hostSnapshot.Kind != 10 || guestSnapshot.Kind != 10 {
		t.Fatalf("fixed tick should broadcast snapshots, host=%+v guest=%+v", hostSnapshot, guestSnapshot)
	}
	var hostState struct {
		Tick    uint64 `json:"tick"`
		Players [2]struct {
			X int `json:"x"`
		} `json:"players"`
		InputIDs [2]uint32 `json:"input_ids"`
		Hash     string    `json:"state_hash"`
	}
	if err := json.Unmarshal(hostSnapshot.Payload, &hostState); err != nil {
		t.Fatal(err)
	}
	if hostState.Tick != 6 || hostState.Players[0].X != 1 || hostState.Players[1].X != 6 || hostState.InputIDs != [2]uint32{1, 1} || len(hostState.Hash) != 64 {
		t.Fatalf("server snapshot should reflect validated inputs and fixed tick: %+v", hostState)
	}
	_ = host.CloseNow()
	aborted := readFrame(t, guest)
	if aborted.Kind != 11 || !strings.Contains(string(aborted.Payload), "aborted") {
		t.Fatalf("disconnect should end the cooperative session without a reward: %+v", aborted)
	}
}

func dialAndHello(t *testing.T, url, clientID string) *websocket.Conn {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	conn, _, err := websocket.Dial(ctx, url, nil)
	if err != nil {
		t.Fatal(err)
	}
	hello, _ := json.Marshal(map[string]string{"client_id": clientID, "nonce": "test-nonce-0000001"})
	sendAndRead(t, conn, protocol.Frame{Version: 1, Kind: 1, Sequence: 1, Payload: hello})
	return conn
}

func sendAndRead(t *testing.T, conn *websocket.Conn, frame protocol.Frame) protocol.Frame {
	t.Helper()
	data, err := frame.MarshalBinary()
	if err != nil {
		t.Fatal(err)
	}
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	if err := conn.Write(ctx, websocket.MessageBinary, data); err != nil {
		t.Fatal(err)
	}
	return readFrameContext(t, conn, ctx)
}

func readFrame(t *testing.T, conn *websocket.Conn) protocol.Frame {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	return readFrameContext(t, conn, ctx)
}

func readFrameContext(t *testing.T, conn *websocket.Conn, ctx context.Context) protocol.Frame {
	t.Helper()
	typ, data, err := conn.Read(ctx)
	if err != nil {
		t.Fatal(err)
	}
	if typ != websocket.MessageBinary {
		t.Fatalf("message type = %v, want binary", typ)
	}
	response, err := protocol.Parse(data)
	if err != nil {
		t.Fatal(err)
	}
	return response
}
