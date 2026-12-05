package lobby

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"anima-wilds/server/internal/protocol"
	authoritativeArena "anima-wilds/server/internal/simulation/arena"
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

func TestSessionMessageTokenBucketBurstRefillAndIsolation(t *testing.T) {
	start := time.Unix(100, 0)
	session := &clientSession{rateBurst: messageBurst, ratePerSecond: messageRate}
	for i := 0; i < int(messageBurst); i++ {
		if !session.allowMessage(start) {
			t.Fatalf("initial burst was rejected at message %d", i+1)
		}
	}
	if session.allowMessage(start) {
		t.Fatal("message after the initial burst should be rate limited")
	}
	refill := start.Add(250 * time.Millisecond)
	for i := 0; i < 30; i++ {
		if !session.allowMessage(refill) {
			t.Fatalf("refill should allow message %d of 30", i+1)
		}
	}
	if session.allowMessage(refill) {
		t.Fatal("refill must be bounded to 30 messages after 250 ms")
	}

	otherSession := &clientSession{rateBurst: messageBurst, ratePerSecond: messageRate}
	if !otherSession.allowMessage(refill) {
		t.Fatal("one session's rate limit must not consume another session's allowance")
	}
	fullRefill := start.Add(3 * time.Second)
	for i := 0; i < int(messageBurst); i++ {
		if !session.allowMessage(fullRefill) {
			t.Fatalf("token bucket should refill to its burst cap, failed at message %d", i+1)
		}
	}
	if session.allowMessage(fullRefill) {
		t.Fatal("full refill must remain capped at the configured burst")
	}
}

func TestOverLimitSessionGetsErrorThenCloses(t *testing.T) {
	gameServer := NewServer()
	gameServer.messageBurst = 2
	gameServer.messageRate = 0
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	conn := dialAndHello(t, url, "rate-limited-client")
	defer conn.CloseNow()
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	for sequence := uint32(2); sequence <= 4; sequence++ {
		payload, _ := json.Marshal(map[string]string{"nonce": "rate-limit-smoke"})
		frame, err := (protocol.Frame{Version: protocol.Version, Kind: 7, Sequence: sequence, Payload: payload}).MarshalBinary()
		if err != nil {
			t.Fatal(err)
		}
		if err := conn.Write(ctx, websocket.MessageBinary, frame); err != nil {
			t.Fatal(err)
		}
	}
	for sequence := 0; sequence < 2; sequence++ {
		response := readFrame(t, conn)
		if response.Kind != 7 {
			t.Fatalf("messages within the burst should receive Pong, got %+v", response)
		}
	}
	limited := readFrame(t, conn)
	if limited.Kind != 6 || !strings.Contains(string(limited.Payload), `"code":"rate_limited"`) {
		t.Fatalf("over-limit traffic should receive explicit Error(rate_limited), got %+v", limited)
	}
	if _, _, err := conn.Read(ctx); err == nil {
		t.Fatal("an over-limit session should close after reporting the error")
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
	if update := readFrame(t, host); update.Kind != 5 || !bytes.Contains(update.Payload, []byte(`"member_count":2`)) {
		t.Fatalf("host should be notified when the second member joins: %+v", update)
	}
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

func TestAuthoritativeArenaStartInputsSnapshotsAndKnockoutResult(t *testing.T) {
	gameServer := NewServer()
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host, guest, roomID := createArenaRoom(t, url, "arena-host", "arena-guest")
	defer host.CloseNow()
	defer guest.CloseNow()
	startHost := sendAndRead(t, host, protocol.Frame{Version: protocol.Version3, Kind: 13, Sequence: 3, Payload: []byte("{}")})
	startGuest := readFrame(t, guest)
	if startHost.Version != protocol.Version3 || startHost.Kind != 13 || startGuest.Version != protocol.Version3 || startGuest.Kind != 13 {
		t.Fatalf("both clients should receive authoritative arena Start: host=%+v guest=%+v", startHost, startGuest)
	}
	var hostStart, guestStart struct {
		RulesVersion string `json:"rules_version"`
		PlayerSlot   int    `json:"player_slot"`
		Snapshot     struct {
			StateHash string `json:"state_hash"`
		} `json:"snapshot"`
	}
	if err := json.Unmarshal(startHost.Payload, &hostStart); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(startGuest.Payload, &guestStart); err != nil {
		t.Fatal(err)
	}
	if hostStart.RulesVersion != authoritativeArena.RulesVersion || guestStart.RulesVersion != authoritativeArena.RulesVersion || hostStart.PlayerSlot != 0 || guestStart.PlayerSlot != 1 || hostStart.Snapshot.StateHash != guestStart.Snapshot.StateHash {
		t.Fatalf("start responses must assign slots over one authoritative state: host=%+v guest=%+v", hostStart, guestStart)
	}
	malicious, _ := json.Marshal(map[string]any{"input_id": 1, "action": "light", "damage": 9999})
	invalid := sendAndRead(t, host, protocol.Frame{Version: protocol.Version3, Kind: 14, Sequence: 4, Payload: malicious})
	if invalid.Version != protocol.Version3 || invalid.Kind != 17 || !bytes.Contains(invalid.Payload, []byte("invalid_input")) {
		t.Fatalf("client-authored damage should be rejected by the arena server: %+v", invalid)
	}

	const finalTick = 209
	for tick := uint32(1); tick <= finalTick; tick++ {
		hostAction, guestAction := "wait", "wait"
		if tick <= 40 {
			hostAction, guestAction = "east", "west"
		} else if (tick-41)%24 == 0 {
			hostAction = "light"
		}
		writeTestFrame(t, host, protocol.Frame{Version: protocol.Version3, Kind: 14, Sequence: tick + 4, Payload: mustJSON(t, map[string]any{"input_id": tick, "action": hostAction})})
		writeTestFrame(t, guest, protocol.Frame{Version: protocol.Version3, Kind: 14, Sequence: tick + 2, Payload: mustJSON(t, map[string]any{"input_id": tick, "action": guestAction})})
		waitQueuedArenaInputs(t, gameServer, roomID, [2]uint32{tick, tick})
		gameServer.TickOnce()
		time.Sleep(time.Second / authoritativeArena.TickRate)
	}
	hostSnapshot, hostResult := readArenaTerminal(t, host)
	guestSnapshot, guestResult := readArenaTerminal(t, guest)
	var hostState, guestState struct {
		Tick      uint64    `json:"tick"`
		InputIDs  [2]uint32 `json:"input_ids"`
		StateHash string    `json:"state_hash"`
	}
	var hostEnd, guestEnd struct {
		Outcome    string `json:"outcome"`
		WinnerSlot int    `json:"winner_slot"`
		StateHash  string `json:"state_hash"`
	}
	if err := json.Unmarshal(hostSnapshot.Payload, &hostState); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(guestSnapshot.Payload, &guestState); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(hostResult.Payload, &hostEnd); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(guestResult.Payload, &guestEnd); err != nil {
		t.Fatal(err)
	}
	if hostSnapshot.Kind != 15 || guestSnapshot.Kind != 15 || hostResult.Kind != 16 || guestResult.Kind != 16 || hostState != guestState || hostState.Tick != uint64(finalTick) || hostState.InputIDs != [2]uint32{finalTick, finalTick} || hostEnd != guestEnd || hostEnd.Outcome != "slot_0_wins" || hostEnd.WinnerSlot != 0 || hostEnd.StateHash != hostState.StateHash {
		t.Fatalf("two clients must receive identical authoritative KO state/result: host=%+v/%+v guest=%+v/%+v", hostState, hostEnd, guestState, guestEnd)
	}
}

func TestAuthoritativeArenaDisconnectAbortsMatch(t *testing.T) {
	gameServer := NewServer()
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host, guest, _ := createArenaRoom(t, url, "abort-host", "abort-guest")
	start := sendAndRead(t, host, protocol.Frame{Version: protocol.Version3, Kind: 13, Sequence: 3, Payload: []byte("{}")})
	guestStart := readFrame(t, guest)
	if start.Kind != 13 || guestStart.Kind != 13 {
		t.Fatal("both participants must receive arena start before disconnect")
	}
	_ = host.CloseNow()
	result := readFrame(t, guest)
	var terminal struct {
		Outcome    string `json:"outcome"`
		WinnerSlot int    `json:"winner_slot"`
		StateHash  string `json:"state_hash"`
	}
	if err := json.Unmarshal(result.Payload, &terminal); err != nil {
		t.Fatal(err)
	}
	if result.Version != protocol.Version3 || result.Kind != 16 || terminal.Outcome != "aborted" || terminal.WinnerSlot != -1 || len(terminal.StateHash) != 64 {
		t.Fatalf("remaining participant should receive an authoritative v3 abort result: frame=%+v result=%+v", result, terminal)
	}
}

func createArenaRoom(t *testing.T, url, hostID, guestID string) (*websocket.Conn, *websocket.Conn, string) {
	t.Helper()
	host := dialAndHello(t, url, hostID)
	created := sendAndRead(t, host, protocol.Frame{Version: protocol.Version, Kind: 3, Sequence: 2, Payload: []byte("{}")})
	var roomInfo struct {
		RoomID string `json:"room_id"`
	}
	if err := json.Unmarshal(created.Payload, &roomInfo); err != nil || roomInfo.RoomID == "" {
		t.Fatalf("could not create arena room: %+v %v", created, err)
	}
	guest := dialAndHello(t, url, guestID)
	joinPayload, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID})
	joined := sendAndRead(t, guest, protocol.Frame{Version: protocol.Version, Kind: 4, Sequence: 2, Payload: joinPayload})
	if joined.Kind != 5 {
		t.Fatalf("guest could not join arena room: %+v", joined)
	}
	hostUpdated := readFrame(t, host)
	if hostUpdated.Kind != 5 || !bytes.Contains(hostUpdated.Payload, []byte(`"member_count":2`)) {
		t.Fatalf("host should be notified when the second member joins: %+v", hostUpdated)
	}
	return host, guest, roomInfo.RoomID
}

func waitQueuedArenaInputs(t *testing.T, server *Server, roomID string, expected [2]uint32) {
	t.Helper()
	deadline := time.Now().Add(time.Second)
	for time.Now().Before(deadline) {
		server.mu.Lock()
		currentRoom := server.rooms[roomID]
		queued := currentRoom != nil && currentRoom.arenaGame != nil && currentRoom.arenaGame.Snapshot().InputIDs == expected
		server.mu.Unlock()
		if queued {
			return
		}
		time.Sleep(time.Millisecond)
	}
	t.Fatalf("arena input IDs %v were not queued", expected)
}

func readArenaTerminal(t *testing.T, conn *websocket.Conn) (protocol.Frame, protocol.Frame) {
	t.Helper()
	var snapshot protocol.Frame
	for {
		frame := readFrame(t, conn)
		if frame.Version != protocol.Version3 {
			t.Fatalf("unexpected protocol version in arena stream: %+v", frame)
		}
		if frame.Kind == 15 {
			snapshot = frame
		} else if frame.Kind == 16 {
			if snapshot.Kind == 0 {
				t.Fatal("terminal result was not preceded by a final arena snapshot")
			}
			return snapshot, frame
		}
	}
}

func writeTestFrame(t *testing.T, conn *websocket.Conn, frame protocol.Frame) {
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
}

func mustJSON(t *testing.T, value any) []byte {
	t.Helper()
	data, err := json.Marshal(value)
	if err != nil {
		t.Fatal(err)
	}
	return data
}

func TestCooperativeFaultScheduleAndReconnectRejectsReplayedSequence(t *testing.T) {
	gameServer := NewServer()
	gameServer.seedSource = func() (uint64, error) { return 0x5eed1234, nil }
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	proxy := delayedWebSocketProxy(t, "ws"+strings.TrimPrefix(httpServer.URL, "http")+"/ws")
	t.Cleanup(proxy.Close)
	url := "ws" + strings.TrimPrefix(proxy.URL, "http") + "/ws"
	host := dialAndHello(t, url, "fault-host")
	guest := dialAndHello(t, url, "fault-guest")
	defer guest.CloseNow()
	created := sendAndRead(t, host, protocol.Frame{Version: 1, Kind: 3, Sequence: 2, Payload: []byte("{}")})
	var roomInfo struct {
		RoomID string `json:"room_id"`
	}
	if err := json.Unmarshal(created.Payload, &roomInfo); err != nil {
		t.Fatal(err)
	}
	joinPayload, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID})
	sendAndRead(t, guest, protocol.Frame{Version: 1, Kind: 4, Sequence: 2, Payload: joinPayload})
	if update := readFrame(t, host); update.Kind != 5 || !bytes.Contains(update.Payload, []byte(`"member_count":2`)) {
		t.Fatalf("host should be notified when the second member joins: %+v", update)
	}
	start, _ := (protocol.Frame{Version: protocol.Version2, Kind: 8, Sequence: 3, Payload: []byte("{}")}).MarshalBinary()
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	if err := host.Write(ctx, websocket.MessageBinary, start); err != nil {
		t.Fatal(err)
	}
	hostStarted := readFrame(t, host)
	guestStarted := readFrame(t, guest)
	if hostStarted.Kind != 8 || guestStarted.Kind != 8 {
		t.Fatal("both participants must receive Start before fault injection")
	}
	var hostStart struct {
		ReconnectToken string `json:"reconnect_token"`
	}
	if err := json.Unmarshal(hostStarted.Payload, &hostStart); err != nil || len(hostStart.ReconnectToken) != 32 {
		t.Fatalf("Start must issue a slot-bound reconnect token: %+v, %v", hostStart, err)
	}
	queue := func(conn *websocket.Conn, sequence uint32, inputID uint32, action string) {
		t.Helper()
		payload, _ := json.Marshal(map[string]any{"input_id": inputID, "action": action})
		frame, err := (protocol.Frame{Version: protocol.Version2, Kind: 9, Sequence: sequence, Payload: payload}).MarshalBinary()
		if err != nil {
			t.Fatal(err)
		}
		if err := conn.Write(ctx, websocket.MessageBinary, frame); err != nil {
			t.Fatal(err)
		}
	}
	queue(host, 4, 1, "east")
	waitQueuedInputs(t, gameServer, roomInfo.RoomID, [2]uint32{1, 0})
	gameServer.TickOnce()      // guest input is deliberately absent for this tick.
	queue(guest, 3, 1, "west") // proxy delays the frame before delivering it.
	waitQueuedInputs(t, gameServer, roomInfo.RoomID, [2]uint32{1, 1})
	gameServer.TickOnce()
	gameServer.TickOnce() // both clients intentionally drop input for tick three.
	queue(host, 5, 2, "south")
	queue(guest, 4, 2, "north") // the proxy delivers these with different fixed delays.
	waitQueuedInputs(t, gameServer, roomInfo.RoomID, [2]uint32{2, 2})
	gameServer.TickOnce()
	gameServer.TickOnce()
	gameServer.TickOnce() // tick six publishes the shared snapshot.
	hostSnapshot := readFrame(t, host)
	guestSnapshot := readFrame(t, guest)
	if hostSnapshot.Kind != 10 || guestSnapshot.Kind != 10 {
		t.Fatalf("delayed/dropped inputs should still converge on a periodic snapshot: host=%+v guest=%+v", hostSnapshot, guestSnapshot)
	}
	var hostState, guestState struct {
		Tick      uint64    `json:"tick"`
		InputIDs  [2]uint32 `json:"input_ids"`
		StateHash string    `json:"state_hash"`
	}
	if err := json.Unmarshal(hostSnapshot.Payload, &hostState); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(guestSnapshot.Payload, &guestState); err != nil {
		t.Fatal(err)
	}
	if hostState != guestState || hostState.Tick != 6 || hostState.InputIDs != [2]uint32{2, 2} {
		t.Fatalf("fixed fault schedule must converge at tick six: host=%+v guest=%+v", hostState, guestState)
	}
	if hostState.StateHash != "7fd1a834afb203a74ca32e1445aa00017d4ca291017f93d7755cb9c697b97463" {
		t.Fatalf("seeded fault schedule changed unexpectedly: hash=%s", hostState.StateHash)
	}
	t.Logf("fault-schedule tick-six hash=%s", hostState.StateHash)
	_ = host.CloseNow() // abrupt connection loss authoritatively aborts the match.
	aborted := readFrame(t, guest)
	if aborted.Version != protocol.Version2 || aborted.Kind != 11 || !strings.Contains(string(aborted.Payload), `"outcome":"aborted"`) {
		t.Fatalf("remaining participant should receive an authoritative abort: %+v", aborted)
	}
	var result struct {
		StateHash string `json:"state_hash"`
	}
	if err := json.Unmarshal(aborted.Payload, &result); err != nil {
		t.Fatal(err)
	}
	gameServer.mu.Lock()
	serverHash := gameServer.rooms[roomInfo.RoomID].game.StateHash()
	gameServer.mu.Unlock()
	if len(result.StateHash) != 64 || result.StateHash != serverHash {
		t.Fatalf("abort result must bind the server's terminal state: result=%s server=%s", result.StateHash, serverHash)
	}
	// A fresh connection can retrieve the same authoritative abort once; replaying
	reconnected := dialAndHello(t, url, "fault-host-reconnected")
	defer reconnected.CloseNow()
	resumePayload, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID, "reconnect_token": hostStart.ReconnectToken})
	resume, _ := (protocol.Frame{Version: protocol.Version2, Kind: 12, Sequence: 2, Payload: resumePayload}).MarshalBinary()
	if err := reconnected.Write(ctx, websocket.MessageBinary, resume); err != nil {
		t.Fatal(err)
	}
	if err := reconnected.Write(ctx, websocket.MessageBinary, resume); err != nil {
		t.Fatal(err)
	}
	resumedAbort := readFrame(t, reconnected)
	if resumedAbort.Kind != 11 {
		t.Fatalf("reconnected session should retrieve the authoritative terminal result: %+v", resumedAbort)
	}
	if !bytes.Equal(resumedAbort.Payload, aborted.Payload) {
		t.Fatal("the remaining peer and reconnected peer must receive the identical abort result")
	}
	readCtx, readCancel := context.WithTimeout(context.Background(), time.Second)
	defer readCancel()
	if _, _, err := reconnected.Read(readCtx); err == nil {
		t.Fatal("duplicate resume sequence after reconnect must close the session without another result")
	}
	replayedToken := dialAndHello(t, url, "fault-host-token-replay")
	defer replayedToken.CloseNow()
	if err := replayedToken.Write(ctx, websocket.MessageBinary, resume); err != nil {
		t.Fatal(err)
	}
	replayRejected := readFrame(t, replayedToken)
	if replayRejected.Version != protocol.Version2 || replayRejected.Kind != 6 || !strings.Contains(string(replayRejected.Payload), "already used") {
		t.Fatalf("a consumed reconnect token must be rejected even with a fresh sequence: %+v", replayRejected)
	}

	// The old match stays terminal. New sessions can start a fresh room and
	// receive one shared authoritative start state after the abort.
	restartHost := dialAndHello(t, url, "restart-host")
	restartGuest := dialAndHello(t, url, "restart-guest")
	defer restartHost.CloseNow()
	defer restartGuest.CloseNow()
	restartRoom := sendAndRead(t, restartHost, protocol.Frame{Version: 1, Kind: 3, Sequence: 2, Payload: []byte("{}")})
	var restartInfo struct {
		RoomID string `json:"room_id"`
	}
	if err := json.Unmarshal(restartRoom.Payload, &restartInfo); err != nil {
		t.Fatal(err)
	}
	restartJoin, _ := json.Marshal(map[string]string{"room_id": restartInfo.RoomID})
	sendAndRead(t, restartGuest, protocol.Frame{Version: 1, Kind: 4, Sequence: 2, Payload: restartJoin})
	if update := readFrame(t, restartHost); update.Kind != 5 || !bytes.Contains(update.Payload, []byte(`"member_count":2`)) {
		t.Fatalf("restart host should be notified when the second member joins: %+v", update)
	}
	restartFrame, _ := (protocol.Frame{Version: protocol.Version2, Kind: 8, Sequence: 3, Payload: []byte("{}")}).MarshalBinary()
	if err := restartHost.Write(ctx, websocket.MessageBinary, restartFrame); err != nil {
		t.Fatal(err)
	}
	restartedHostState := readFrame(t, restartHost)
	restartedGuestState := readFrame(t, restartGuest)
	var restartedHost, restartedGuest struct {
		PlayerSlot int `json:"player_slot"`
		Snapshot   struct {
			Seed      string `json:"seed"`
			StateHash string `json:"state_hash"`
		} `json:"snapshot"`
	}
	if err := json.Unmarshal(restartedHostState.Payload, &restartedHost); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(restartedGuestState.Payload, &restartedGuest); err != nil {
		t.Fatal(err)
	}
	if restartedHostState.Kind != 8 || restartedGuestState.Kind != 8 || restartedHost.PlayerSlot != 0 || restartedGuest.PlayerSlot != 1 || restartedHost.Snapshot.Seed != restartedGuest.Snapshot.Seed || restartedHost.Snapshot.StateHash != restartedGuest.Snapshot.StateHash {
		t.Fatal("a fresh room after abort should restart with one shared authoritative state")
	}
}

func waitQueuedInputs(t *testing.T, server *Server, roomID string, expected [2]uint32) {
	t.Helper()
	deadline := time.Now().Add(time.Second)
	for time.Now().Before(deadline) {
		server.mu.Lock()
		currentRoom := server.rooms[roomID]
		queued := currentRoom != nil && currentRoom.game != nil && currentRoom.game.Snapshot().InputIDs == expected
		server.mu.Unlock()
		if queued {
			return
		}
		time.Sleep(time.Millisecond)
	}
	t.Fatalf("input fault schedule did not queue IDs %v", expected)
}

func delayedWebSocketProxy(t *testing.T, upstreamURL string) *httptest.Server {
	t.Helper()
	mux := http.NewServeMux()
	mux.HandleFunc("GET /ws", func(w http.ResponseWriter, r *http.Request) {
		client, err := websocket.Accept(w, r, nil)
		if err != nil {
			return
		}
		ctx, cancel := context.WithCancel(r.Context())
		defer cancel()
		upstream, _, err := websocket.Dial(ctx, upstreamURL, nil)
		if err != nil {
			client.CloseNow()
			return
		}
		defer client.CloseNow()
		defer upstream.CloseNow()
		forwardDone := make(chan struct{})
		go func() {
			defer close(forwardDone)
			defer cancel()
			for {
				messageType, data, readErr := upstream.Read(ctx)
				if readErr != nil {
					return
				}
				if writeErr := client.Write(ctx, messageType, data); writeErr != nil {
					return
				}
			}
		}()
		for {
			messageType, data, readErr := client.Read(ctx)
			if readErr != nil {
				return
			}
			frame, parseErr := protocol.Parse(data)
			if parseErr == nil && frame.Version == protocol.Version2 && frame.Kind == 9 {
				// Fixed sequence-derived jitter delays both clients differently while
				// retaining frame order on each reliable WebSocket connection.
				time.Sleep(time.Duration(25+int(frame.Sequence%4)*15) * time.Millisecond)
			}
			if writeErr := upstream.Write(ctx, messageType, data); writeErr != nil {
				return
			}
		}
	})
	return httptest.NewServer(mux)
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
