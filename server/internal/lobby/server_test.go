package lobby

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"anima-wilds/server/internal/protocol"
	authoritativeArena "anima-wilds/server/internal/simulation/arena"
	"anima-wilds/server/internal/simulation/cooperative"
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

func TestAuthoritativeTeamArenaFourClientStartAndSnapshot(t *testing.T) {
	gameServer := NewServer()
	gameServer.seedSource = func() (uint64, error) { return 77, nil }
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host := dialAndHello(t, url, "team-host")
	defer host.CloseNow()
	created := sendAndRead(t, host, protocol.Frame{Version: protocol.Version, Kind: 3, Sequence: 2, Payload: []byte(`{}`)})
	if created.Kind != 5 {
		t.Fatalf("create kind=%d want room ready", created.Kind)
	}
	var roomInfo struct {
		RoomID string `json:"room_id"`
	}
	if err := json.Unmarshal(created.Payload, &roomInfo); err != nil {
		t.Fatal(err)
	}
	clients := [4]*websocket.Conn{host}
	for slot := 1; slot < 4; slot++ {
		guest := dialAndHello(t, url, fmt.Sprintf("team-player-%d", slot))
		defer guest.CloseNow()
		clients[slot] = guest
		joinPayload, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID})
		joined := sendAndRead(t, guest, protocol.Frame{Version: protocol.Version, Kind: 4, Sequence: 2, Payload: joinPayload})
		if joined.Kind != 5 {
			t.Fatalf("player %d join failed: %#v", slot, joined)
		}
		hostNotice := readFrame(t, host)
		if hostNotice.Kind != 5 || !bytes.Contains(hostNotice.Payload, []byte(fmt.Sprintf(`"member_count":%d`, slot+1))) {
			t.Fatalf("host member count update: %#v", hostNotice)
		}
	}
	writeTestFrame(t, host, protocol.Frame{Version: protocol.Version4, Kind: 20, Sequence: 3, Payload: []byte(`{}`)})
	assigned := map[int]int{}
	for slot, client := range clients {
		start := readFrame(t, client)
		snapshot := readFrame(t, client)
		if start.Version != protocol.Version4 || start.Kind != 21 || snapshot.Version != protocol.Version4 || snapshot.Kind != 23 {
			t.Fatalf("slot %d got start/snapshot %#v %#v", slot, start, snapshot)
		}
		if len(start.Payload) > protocol.MaxPayload || len(snapshot.Payload) > protocol.MaxPayload {
			t.Fatalf("team payload exceeded frame bound: start=%d snapshot=%d", len(start.Payload), len(snapshot.Payload))
		}
		var payload struct {
			PlayerSlot int `json:"player_slot"`
			Team       int `json:"team"`
		}
		if err := json.Unmarshal(start.Payload, &payload); err != nil {
			t.Fatal(err)
		}
		if payload.PlayerSlot != slot || payload.Team != slot/2 {
			t.Fatalf("wrong slot/team assignment for join order %d: %+v", slot, payload)
		}
		assigned[payload.PlayerSlot]++
	}
	for slot := 0; slot < 4; slot++ {
		if assigned[slot] != 1 {
			t.Fatalf("slot %d assigned %d times", slot, assigned[slot])
		}
	}
	spectator := dialAndHello(t, url, "team-viewer")
	defer spectator.CloseNow()
	spectatorRequest, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID})
	writeTestFrame(t, spectator, protocol.Frame{Version: protocol.Version, Kind: 13, Sequence: 2, Payload: spectatorRequest})
	spectatorAck := readFrame(t, spectator)
	spectatorSnapshot := readFrame(t, spectator)
	if spectatorAck.Version != protocol.Version || spectatorAck.Kind != 14 || spectatorSnapshot.Version != protocol.Version4 || spectatorSnapshot.Kind != 23 {
		t.Fatalf("team spectator did not receive role and snapshot: %#v %#v", spectatorAck, spectatorSnapshot)
	}
	for slot, client := range clients {
		sequence := uint32(3)
		if slot == 0 {
			sequence = 4
		}
		writeTestFrame(t, client, protocol.Frame{Version: protocol.Version4, Kind: 22, Sequence: sequence, Payload: []byte(`{"input_id":1,"action":"wait"}`)})
		sequence++
		writeTestFrame(t, client, protocol.Frame{Version: protocol.Version4, Kind: 20, Sequence: sequence, Payload: []byte(`{}`)})
		ack := readFrame(t, client)
		if ack.Version != protocol.Version4 || ack.Kind != 26 || !bytes.Contains(ack.Payload, []byte(`"start_rejected"`)) {
			t.Fatalf("slot %d did not receive typed rejection after queued input: %#v", slot, ack)
		}
	}
	gameServer.TickOnce()
	for slot, client := range clients {
		frame := readFrame(t, client)
		if frame.Version != protocol.Version4 || frame.Kind != 23 {
			t.Fatalf("slot %d did not receive authoritative team snapshot: %#v", slot, frame)
		}
		var snapshot authoritativeArena.TeamWireSnapshot
		if err := json.Unmarshal(frame.Payload, &snapshot); err != nil {
			t.Fatal(err)
		}
		if snapshot.Tick != 1 || snapshot.InputIDs != [4]uint32{1, 1, 1, 1} || snapshot.StateHash == "" {
			t.Fatalf("unexpected synchronized team snapshot: tick=%d inputs=%v hash=%q", snapshot.Tick, snapshot.InputIDs, snapshot.StateHash)
		}
	}
	spectatorTick := readFrame(t, spectator)
	if spectatorTick.Version != protocol.Version4 || spectatorTick.Kind != 23 {
		t.Fatalf("team spectator did not receive live snapshot: %#v", spectatorTick)
	}
}

func TestTeamArenaReconnectRestoresAssignedSlotAndContinues(t *testing.T) {
	gameServer := NewServer()
	gameServer.seedSource = func() (uint64, error) { return 78, nil }
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	players := [4]*websocket.Conn{}
	players[0] = dialAndHello(t, url, "reconnect-host")
	defer players[0].CloseNow()
	created := sendAndRead(t, players[0], protocol.Frame{Version: protocol.Version, Kind: 3, Sequence: 2, Payload: []byte(`{}`)})
	var roomInfo struct {
		RoomID string `json:"room_id"`
	}
	if err := json.Unmarshal(created.Payload, &roomInfo); err != nil {
		t.Fatal(err)
	}
	for slot := 1; slot < 4; slot++ {
		players[slot] = dialAndHello(t, url, fmt.Sprintf("reconnect-player-%d", slot))
		defer players[slot].CloseNow()
		payload, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID})
		sendAndRead(t, players[slot], protocol.Frame{Version: protocol.Version, Kind: 4, Sequence: 2, Payload: payload})
		readFrame(t, players[0])
	}
	writeTestFrame(t, players[0], protocol.Frame{Version: protocol.Version4, Kind: 20, Sequence: 3, Payload: []byte(`{}`)})
	var reconnectToken string
	for slot, player := range players {
		start := readFrame(t, player)
		readFrame(t, player)
		var payload struct {
			PlayerSlot     int    `json:"player_slot"`
			ReconnectToken string `json:"reconnect_token"`
		}
		if err := json.Unmarshal(start.Payload, &payload); err != nil {
			t.Fatal(err)
		}
		if payload.PlayerSlot != slot {
			t.Fatalf("slot %d received assignment %d", slot, payload.PlayerSlot)
		}
		if slot == 2 {
			reconnectToken = payload.ReconnectToken
		}
	}
	players[2].CloseNow()
	deadline := time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) {
		gameServer.mu.Lock()
		room := gameServer.rooms[roomInfo.RoomID]
		paused := room != nil && !room.teamArenaDisconnectedUntil[2].IsZero()
		gameServer.mu.Unlock()
		if paused {
			break
		}
		time.Sleep(time.Millisecond)
	}
	gameServer.mu.Lock()
	paused := !gameServer.rooms[roomInfo.RoomID].teamArenaDisconnectedUntil[2].IsZero()
	gameServer.mu.Unlock()
	if !paused {
		t.Fatal("disconnected team slot did not enter reconnect pause")
	}
	for slot, player := range players {
		if slot == 2 {
			continue
		}
		pauseNotice := readFrame(t, player)
		if pauseNotice.Version != protocol.Version4 || pauseNotice.Kind != 26 {
			t.Fatalf("peer slot %d missed disconnect pause notice: %#v", slot, pauseNotice)
		}
	}
	reconnected := dialAndHello(t, url, "reconnected-player-two")
	defer reconnected.CloseNow()
	resumePayload, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID, "reconnect_token": reconnectToken})
	writeTestFrame(t, reconnected, protocol.Frame{Version: protocol.Version4, Kind: 25, Sequence: 2, Payload: resumePayload})
	resume := readFrame(t, reconnected)
	if resume.Version != protocol.Version4 || resume.Kind != 21 {
		t.Fatalf("team resume did not restore assignment: %#v", resume)
	}
	var resumed struct {
		PlayerSlot     int    `json:"player_slot"`
		Team           int    `json:"team"`
		ReconnectToken string `json:"reconnect_token"`
	}
	if err := json.Unmarshal(resume.Payload, &resumed); err != nil {
		t.Fatal(err)
	}
	if resumed.PlayerSlot != 2 || resumed.Team != 1 || resumed.ReconnectToken == reconnectToken {
		t.Fatalf("resume did not preserve slot/rotate token: %+v", resumed)
	}
	for slot, player := range players {
		if slot != 2 {
			frame := readFrame(t, player)
			if frame.Version != protocol.Version4 || frame.Kind != 23 {
				t.Fatalf("peer slot %d missed resume snapshot: %#v", slot, frame)
			}
		}
	}
	writeTestFrame(t, reconnected, protocol.Frame{Version: protocol.Version4, Kind: 22, Sequence: 3, Payload: []byte(`{"input_id":1,"action":"wait"}`)})
	writeTestFrame(t, reconnected, protocol.Frame{Version: protocol.Version4, Kind: 20, Sequence: 4, Payload: []byte(`{}`)})
	barrier := readFrame(t, reconnected)
	if barrier.Version != protocol.Version4 || barrier.Kind != 26 {
		t.Fatalf("post-input barrier response missing: %#v", barrier)
	}
	gameServer.TickOnce()
	for slot, player := range players {
		if slot == 2 {
			continue
		}
		frame := readFrame(t, player)
		if frame.Version != protocol.Version4 || frame.Kind != 23 {
			t.Fatalf("peer slot %d missed post-reconnect tick: %#v", slot, frame)
		}
	}
	postResume := readFrame(t, reconnected)
	var snapshot authoritativeArena.TeamWireSnapshot
	if json.Unmarshal(postResume.Payload, &snapshot) != nil || snapshot.Tick != 1 || snapshot.InputIDs[2] != 1 {
		t.Fatalf("reconnected slot did not continue the authoritative match: %+v", snapshot)
	}
}

func TestTeamArenaTerminalReplayIsVerifiedByLobby(t *testing.T) {
	gameServer := NewServer()
	gameServer.seedSource = func() (uint64, error) { return 79, nil }
	roomID := "room-000079"
	r := &room{members: make(map[string]struct{}), order: []string{"p0", "p1", "p2", "p3"}, host: "p0"}
	for _, id := range r.order {
		r.members[id] = struct{}{}
		gameServer.sessions[id] = &clientSession{id: id, roomID: roomID}
	}
	gameServer.rooms[roomID] = r
	if _, err := gameServer.startTeamArena(gameServer.sessions["p0"]); err != nil {
		t.Fatal(err)
	}
	var result *authoritativeArena.TeamResult
	var snapshot authoritativeArena.TeamSnapshot
	for tick := 1; tick <= 1200 && result == nil; tick++ {
		snapshot = r.teamArenaGame.Snapshot()
		for slot, fighter := range snapshot.Fighters {
			if fighter.HP <= 0 {
				continue
			}
			targetSlot, best := -1, int64(^uint64(0)>>1)
			for otherSlot, target := range snapshot.Fighters {
				if target.Team == fighter.Team || target.HP <= 0 {
					continue
				}
				dx := int64(target.X - fighter.X)
				if dx < 0 {
					dx = -dx
				}
				dy := int64(target.Y - fighter.Y)
				if dy < 0 {
					dy = -dy
				}
				if dx+dy < best {
					targetSlot, best = otherSlot, dx+dy
				}
			}
			action := "wait"
			if targetSlot >= 0 {
				target := snapshot.Fighters[targetSlot]
				dx, dy := target.X-fighter.X, target.Y-fighter.Y
				if dy > 24*authoritativeArena.FixedScale {
					action = "south"
				} else if dy < -24*authoritativeArena.FixedScale {
					action = "north"
				} else if dx > 84*authoritativeArena.FixedScale {
					action = "east"
				} else if dx < -84*authoritativeArena.FixedScale {
					action = "west"
				} else if fighter.AttackCooldown == 0 {
					action = "light"
				}
			}
			inputID := snapshot.InputIDs[slot] + 1
			if err := r.teamArenaGame.QueueInput(r.order[slot], authoritativeArena.Input{InputID: inputID, Action: action}); err != nil {
				t.Fatalf("tick %d slot %d: %v", tick, slot, err)
			}
		}
		snapshot, result = r.teamArenaGame.Step()
		recordTeamArenaReplaySnapshot(r, snapshot, result)
	}
	if result == nil {
		t.Fatal("team match did not terminate for replay verification")
	}
	r.teamArenaReplayChecked = true
	r.teamArenaReplayVerified = verifyTeamArenaReplay(r, snapshot, result)
	if !r.teamArenaReplayVerified {
		t.Fatalf("lobby did not verify terminal replay: outcome=%s hash=%s", result.Outcome, result.StateHash)
	}
}

func TestPublicRoomDiscoveryExcludesPrivateAndFullRooms(t *testing.T) {
	httpServer := httptest.NewServer(NewHandler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"

	private := dialAndHello(t, url, "private-host")
	defer private.CloseNow()
	if response := sendAndRead(t, private, protocol.Frame{Version: 1, Kind: 3, Sequence: 2, Payload: []byte(`{"visibility":"private"}`)}); response.Kind != 5 {
		t.Fatalf("private room create response kind = %d, want RoomReady", response.Kind)
	}
	public := dialAndHello(t, url, "public-host")
	defer public.CloseNow()
	created := sendAndRead(t, public, protocol.Frame{Version: 1, Kind: 3, Sequence: 2, Payload: []byte(`{"visibility":"public"}`)})
	var publicInfo struct {
		RoomID string `json:"room_id"`
	}
	if created.Kind != 5 || json.Unmarshal(created.Payload, &publicInfo) != nil {
		t.Fatalf("public room creation failed: %#v", created)
	}

	viewer := dialAndHello(t, url, "room-viewer")
	defer viewer.CloseNow()
	listed := sendAndRead(t, viewer, protocol.Frame{Version: 1, Kind: 8, Sequence: 2, Payload: []byte("{}")})
	if listed.Kind != 9 {
		t.Fatalf("list public rooms response kind = %d, want PublicRoomList", listed.Kind)
	}
	var response struct {
		Rooms []publicRoomSummary `json:"rooms"`
	}
	if err := json.Unmarshal(listed.Payload, &response); err != nil {
		t.Fatal(err)
	}
	if len(response.Rooms) != 1 || response.Rooms[0].RoomID != publicInfo.RoomID || response.Rooms[0].MemberCount != 1 {
		t.Fatalf("public listing included a private room or omitted the public room: %+v", response.Rooms)
	}

	joinPayload, _ := json.Marshal(map[string]string{"room_id": publicInfo.RoomID})
	joined := sendAndRead(t, viewer, protocol.Frame{Version: 1, Kind: 4, Sequence: 3, Payload: joinPayload})
	if joined.Kind != 5 {
		t.Fatalf("listed public room was not joinable: %#v", joined)
	}
	updated := sendAndRead(t, viewer, protocol.Frame{Version: 1, Kind: 8, Sequence: 4, Payload: []byte("{}")})
	var afterJoin struct {
		Rooms []publicRoomSummary `json:"rooms"`
	}
	if updated.Kind != 9 || json.Unmarshal(updated.Payload, &afterJoin) != nil || len(afterJoin.Rooms) != 0 {
		t.Fatalf("full public room remained discoverable: kind=%d rooms=%+v", updated.Kind, afterJoin.Rooms)
	}
}

func TestPublicRoomDiscoveryIsSortedAndCapped(t *testing.T) {
	server := NewServer()
	for index := maxPublicRoomsPage + 2; index >= 0; index-- {
		roomID := fmt.Sprintf("room-%06d", index+1)
		sessionID := fmt.Sprintf("session-%d", index)
		server.rooms[roomID] = &room{members: map[string]struct{}{sessionID: {}}, public: true}
	}
	server.rooms["room-private"] = &room{members: map[string]struct{}{"private": {}}, public: false}
	server.rooms["room-full"] = &room{members: map[string]struct{}{"one": {}, "two": {}}, public: true}
	server.rooms["room-started"] = &room{members: map[string]struct{}{"started": {}}, public: true, arenaGame: &authoritativeArena.Game{}}

	rooms, truncated := server.listPublicRooms()
	if len(rooms) != maxPublicRoomsPage || !truncated {
		t.Fatalf("public room page = %d, truncated=%v; want %d, true", len(rooms), truncated, maxPublicRoomsPage)
	}
	for index, summary := range rooms {
		wantID := fmt.Sprintf("room-%06d", index+1)
		if summary.RoomID != wantID || summary.MemberCount != 1 {
			t.Fatalf("room page is not ordered/joinable at %d: %+v, want %s with one member", index, summary, wantID)
		}
	}
}

func TestMatchmakingPairsFIFOClientsIntoPrivateArenaRoom(t *testing.T) {
	gameServer := NewServer()
	gameServer.seedSource = func() (uint64, error) { return 0x5eed1234, nil }
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	first := dialAndHello(t, url, "matchmaking-first")
	second := dialAndHello(t, url, "matchmaking-second")
	defer first.CloseNow()
	defer second.CloseNow()
	queued := sendAndRead(t, first, protocol.Frame{Version: 1, Kind: 10, Sequence: 2, Payload: []byte("{}")})
	if queued.Kind != 11 || !bytes.Contains(queued.Payload, []byte(`"status":"queued"`)) {
		t.Fatalf("first player should receive a queued status: %+v", queued)
	}
	writeTestFrame(t, second, protocol.Frame{Version: 1, Kind: 10, Sequence: 2, Payload: []byte("{}")})
	firstFound, secondFound := readFrame(t, first), readFrame(t, second)
	var firstMatch, secondMatch struct {
		Status      string `json:"status"`
		RoomID      string `json:"room_id"`
		Host        bool   `json:"host"`
		MemberCount int    `json:"member_count"`
	}
	if firstFound.Kind != 11 || secondFound.Kind != 11 || json.Unmarshal(firstFound.Payload, &firstMatch) != nil || json.Unmarshal(secondFound.Payload, &secondMatch) != nil {
		t.Fatalf("both players should receive matchmaking result: first=%+v second=%+v", firstFound, secondFound)
	}
	if firstMatch.Status != "matched" || secondMatch.Status != "matched" || firstMatch.RoomID == "" || firstMatch.RoomID != secondMatch.RoomID || !firstMatch.Host || secondMatch.Host || firstMatch.MemberCount != 2 || secondMatch.MemberCount != 2 {
		t.Fatalf("FIFO pair must share a private 1v1 room with stable host: first=%+v second=%+v", firstMatch, secondMatch)
	}
	gameServer.mu.Lock()
	matchedRoom := gameServer.rooms[firstMatch.RoomID]
	privateRoom := matchedRoom != nil && !matchedRoom.public && len(matchedRoom.members) == 2 && len(matchedRoom.order) == 2 && matchedRoom.host == matchedRoom.order[0]
	queueEmpty := len(gameServer.matchmakingQueue) == 0
	gameServer.mu.Unlock()
	if !privateRoom || !queueEmpty {
		t.Fatalf("match should create a private two-member room and drain the queue: room=%+v queue_empty=%v", matchedRoom, queueEmpty)
	}
	writeTestFrame(t, first, protocol.Frame{Version: 3, Kind: 13, Sequence: 3, Payload: []byte("{}")})
	firstStart, secondStart := readFrame(t, first), readFrame(t, second)
	if firstStart.Version != 3 || firstStart.Kind != 13 || secondStart.Version != 3 || secondStart.Kind != 13 {
		t.Fatalf("matched host should be able to start the authoritative arena: first=%+v second=%+v", firstStart, secondStart)
	}
}

func TestMatchmakingCancellationAndDisconnectRemoveQueuedSession(t *testing.T) {
	gameServer := NewServer()
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	cancelled := dialAndHello(t, url, "matchmaking-cancel")
	defer cancelled.CloseNow()
	if response := sendAndRead(t, cancelled, protocol.Frame{Version: 1, Kind: 10, Sequence: 2, Payload: []byte("{}")}); response.Kind != 11 || !bytes.Contains(response.Payload, []byte(`"queued"`)) {
		t.Fatalf("client should join queue before cancellation: %+v", response)
	}
	cancelResult := sendAndRead(t, cancelled, protocol.Frame{Version: 1, Kind: 12, Sequence: 3, Payload: []byte("{}")})
	if cancelResult.Kind != 11 || !bytes.Contains(cancelResult.Payload, []byte(`"status":"cancelled"`)) {
		t.Fatalf("queue cancellation should be acknowledged: %+v", cancelResult)
	}
	stale := dialAndHello(t, url, "matchmaking-disconnect")
	defer stale.CloseNow()
	if response := sendAndRead(t, stale, protocol.Frame{Version: 1, Kind: 10, Sequence: 2, Payload: []byte("{}")}); response.Kind != 11 || !bytes.Contains(response.Payload, []byte(`"queued"`)) {
		t.Fatalf("disconnect test player should enter queue: %+v", response)
	}
	_ = stale.CloseNow()
	deadline := time.Now().Add(time.Second)
	for time.Now().Before(deadline) {
		gameServer.mu.Lock()
		queueEmpty := len(gameServer.matchmakingQueue) == 0
		gameServer.mu.Unlock()
		if queueEmpty {
			break
		}
		time.Sleep(time.Millisecond)
	}
	gameServer.mu.Lock()
	queueEmpty := len(gameServer.matchmakingQueue) == 0
	gameServer.mu.Unlock()
	if !queueEmpty {
		t.Fatal("disconnect must remove the stale session from matchmaking")
	}
	remaining := dialAndHello(t, url, "matchmaking-remaining")
	defer remaining.CloseNow()
	third := dialAndHello(t, url, "matchmaking-third")
	defer third.CloseNow()
	writeTestFrame(t, remaining, protocol.Frame{Version: 1, Kind: 10, Sequence: 2, Payload: []byte("{}")})
	if response := readFrame(t, remaining); response.Kind != 11 || !bytes.Contains(response.Payload, []byte(`"queued"`)) {
		t.Fatalf("new search should wait rather than match a disconnected stale session: %+v", response)
	}
	writeTestFrame(t, third, protocol.Frame{Version: 1, Kind: 10, Sequence: 2, Payload: []byte("{}")})
	if found := readFrame(t, remaining); found.Kind != 11 || !bytes.Contains(found.Payload, []byte(`"matched"`)) {
		t.Fatalf("remaining live session should pair with the next live client: %+v", found)
	}
	if found := readFrame(t, third); found.Kind != 11 || !bytes.Contains(found.Payload, []byte(`"matched"`)) {
		t.Fatalf("new live client should receive its match: %+v", found)
	}
}

func TestMatchmakingBotFillStartsArenaAndUsesAuthoritativeInputs(t *testing.T) {
	gameServer := NewServer()
	gameServer.matchmakingBotFillDelay = 0
	gameServer.seedSource = func() (uint64, error) { return 0x5eed1234, nil }
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	player := dialAndHello(t, url, "matchmaking-bot-player")
	defer player.CloseNow()
	queued := sendAndRead(t, player, protocol.Frame{Version: protocol.Version, Kind: 10, Sequence: 2, Payload: []byte("{}")})
	if queued.Kind != 11 || !bytes.Contains(queued.Payload, []byte(`"status":"queued"`)) {
		t.Fatalf("player should enter matchmaking before bot fill: %+v", queued)
	}
	gameServer.TickOnce()
	matched, started, snapshotFrame := readFrame(t, player), readFrame(t, player), readFrame(t, player)
	var matchData struct {
		Status string `json:"status"`
		RoomID string `json:"room_id"`
	}
	var startData struct {
		PlayerSlot     int                         `json:"player_slot"`
		ReconnectToken string                      `json:"reconnect_token"`
		Snapshot       authoritativeArena.Snapshot `json:"snapshot"`
	}
	var snapshot authoritativeArena.Snapshot
	if matched.Kind != 11 || json.Unmarshal(matched.Payload, &matchData) != nil || matchData.Status != "matched" || matchData.RoomID == "" {
		t.Fatalf("bot fill should resolve the queued search into a match: %+v", matched)
	}
	if started.Kind != 13 || json.Unmarshal(started.Payload, &startData) != nil || startData.PlayerSlot != 0 || len(startData.ReconnectToken) != 32 || startData.Snapshot.Tick != 0 {
		t.Fatalf("bot fill should automatically start the human in slot zero: %+v", started)
	}
	if snapshotFrame.Kind != 15 || json.Unmarshal(snapshotFrame.Payload, &snapshot) != nil || snapshot.Tick != 1 || snapshot.InputIDs != [2]uint32{0, 1} || snapshot.Fighters[1].X != 444_000 {
		t.Fatalf("bot must submit its first action through authoritative simulation: frame=%+v snapshot=%+v", snapshotFrame, snapshot)
	}
	gameServer.mu.Lock()
	matchRoom := gameServer.rooms[matchData.RoomID]
	validBotRoom := matchRoom != nil && !matchRoom.public && len(matchRoom.members) == 1 && len(matchRoom.order) == 1 && matchRoom.arenaBotSlots[1] && matchRoom.arenaBotSessions[1] != ""
	gameServer.mu.Unlock()
	if !validBotRoom {
		t.Fatalf("bot match should remain a private room with one connected human and a server-controlled second slot: %+v", matchRoom)
	}
}

func TestArenaSpectatorReceivesSnapshotsButCannotControlMatch(t *testing.T) {
	gameServer := NewServer()
	gameServer.seedSource = func() (uint64, error) { return 0x5eed4321, nil }
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host, guest, roomID := createArenaRoom(t, url, "spectator-host", "spectator-guest")
	defer host.CloseNow()
	defer guest.CloseNow()
	writeTestFrame(t, host, protocol.Frame{Version: protocol.Version3, Kind: 13, Sequence: 3, Payload: []byte("{}")})
	if startHost, startGuest := readFrame(t, host), readFrame(t, guest); startHost.Kind != 13 || startGuest.Kind != 13 {
		t.Fatalf("arena should start for both participants before spectators join: host=%+v guest=%+v", startHost, startGuest)
	}
	spectator := dialAndHello(t, url, "arena-spectator")
	writeTestFrame(t, spectator, protocol.Frame{Version: protocol.Version, Kind: 13, Sequence: 2, Payload: mustJSON(t, map[string]string{"room_id": roomID})})
	joined, initial := readFrame(t, spectator), readFrame(t, spectator)
	var joinData struct {
		RoomID         string `json:"room_id"`
		Role           string `json:"role"`
		SpectatorCount int    `json:"spectator_count"`
	}
	var initialSnapshot authoritativeArena.Snapshot
	if joined.Version != protocol.Version || joined.Kind != 14 || json.Unmarshal(joined.Payload, &joinData) != nil || joinData.RoomID != roomID || joinData.Role != "spectator" || joinData.SpectatorCount != 1 || initial.Version != protocol.Version3 || initial.Kind != 15 || json.Unmarshal(initial.Payload, &initialSnapshot) != nil || initialSnapshot.Tick != 0 {
		t.Fatalf("spectator should receive a read-only role and current authoritative snapshot: joined=%+v initial=%+v", joined, initial)
	}
	gameServer.TickOnce()
	hostSnapshot, guestSnapshot, spectatorSnapshot := readFrame(t, host), readFrame(t, guest), readFrame(t, spectator)
	var hostState, guestState, watched authoritativeArena.Snapshot
	if hostSnapshot.Kind != 15 || guestSnapshot.Kind != 15 || spectatorSnapshot.Kind != 15 || json.Unmarshal(hostSnapshot.Payload, &hostState) != nil || json.Unmarshal(guestSnapshot.Payload, &guestState) != nil || json.Unmarshal(spectatorSnapshot.Payload, &watched) != nil || watched.Tick != 1 || watched.StateHash != hostState.StateHash || watched.StateHash != guestState.StateHash {
		t.Fatalf("spectator should receive each live authoritative snapshot: host=%+v guest=%+v spectator=%+v", hostSnapshot, guestSnapshot, spectatorSnapshot)
	}
	writeTestFrame(t, spectator, protocol.Frame{Version: protocol.Version3, Kind: 14, Sequence: 3, Payload: mustJSON(t, map[string]any{"input_id": 1, "action": "east"})})
	if rejected := readFrame(t, spectator); rejected.Version != protocol.Version3 || rejected.Kind != 17 || !bytes.Contains(rejected.Payload, []byte("input_rejected")) {
		t.Fatalf("spectator input must be rejected by the player-only simulation: %+v", rejected)
	}
	gameServer.TickOnce()
	readFrame(t, host)
	readFrame(t, guest)
	secondWatch := readFrame(t, spectator)
	if json.Unmarshal(secondWatch.Payload, &watched) != nil || watched.Tick != 2 || watched.InputIDs != [2]uint32{0, 0} {
		t.Fatalf("rejected spectator action must not mutate the authoritative duel: %+v", watched)
	}
	_ = spectator.CloseNow()
	deadline := time.Now().Add(time.Second)
	for time.Now().Before(deadline) {
		gameServer.mu.Lock()
		current := gameServer.rooms[roomID]
		left := current == nil || len(current.spectators) == 0
		stillRunning := current != nil && current.arenaGame.Status() == "running"
		gameServer.mu.Unlock()
		if left && stillRunning {
			return
		}
		time.Sleep(time.Millisecond)
	}
	t.Fatal("spectator disconnect must remove only the observer and leave the duel running")
}

func TestArenaSpectatorReceivesTerminalAbortResult(t *testing.T) {
	gameServer := NewServer()
	gameServer.arenaReconnectGrace = 0
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host, guest, roomID := createArenaRoom(t, url, "spectator-abort-host", "spectator-abort-guest")
	defer guest.CloseNow()
	writeTestFrame(t, host, protocol.Frame{Version: protocol.Version3, Kind: 13, Sequence: 3, Payload: []byte("{}")})
	readFrame(t, host)
	readFrame(t, guest)
	spectator := dialAndHello(t, url, "arena-abort-spectator")
	defer spectator.CloseNow()
	writeTestFrame(t, spectator, protocol.Frame{Version: protocol.Version, Kind: 13, Sequence: 2, Payload: mustJSON(t, map[string]string{"room_id": roomID})})
	readFrame(t, spectator) // spectator role acknowledgement
	readFrame(t, spectator) // current state
	_ = host.CloseNow()
	if disconnected := readFrame(t, guest); disconnected.Version != protocol.Version3 || disconnected.Kind != 17 {
		t.Fatalf("connected fighter should be notified when its opponent disconnects: %+v", disconnected)
	}
	if pauseNotice := readFrame(t, spectator); pauseNotice.Version != protocol.Version3 || pauseNotice.Kind != 17 {
		t.Fatalf("spectator should be notified that the arena is paused: %+v", pauseNotice)
	}
	gameServer.TickOnce()
	finalSnapshot, finalResult := readFrame(t, spectator), readFrame(t, spectator)
	var snapshot authoritativeArena.Snapshot
	var result authoritativeArena.Result
	if finalSnapshot.Kind != 15 || json.Unmarshal(finalSnapshot.Payload, &snapshot) != nil || snapshot.Status != "aborted" || finalResult.Kind != 16 || json.Unmarshal(finalResult.Payload, &result) != nil || result.Outcome != "aborted" {
		t.Fatalf("spectator should receive terminal snapshot and authoritative result: snapshot=%+v result=%+v", finalSnapshot, finalResult)
	}
}

func TestArenaReplayDownloadsVerifiedFramesAndCommandsInBoundedPages(t *testing.T) {
	gameServer := NewServer()
	gameServer.seedSource = func() (uint64, error) { return 0xabcddcba, nil }
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host, guest, roomID := createArenaRoom(t, url, "replay-host", "replay-guest")
	defer host.CloseNow()
	defer guest.CloseNow()
	writeTestFrame(t, host, protocol.Frame{Version: protocol.Version3, Kind: 13, Sequence: 3, Payload: []byte("{}")})
	if hostStart, guestStart := readFrame(t, host), readFrame(t, guest); hostStart.Kind != 13 || guestStart.Kind != 13 {
		t.Fatalf("both fighters should receive the start state: host=%+v guest=%+v", hostStart, guestStart)
	}
	gameServer.mu.Lock()
	matchRoom := gameServer.rooms[roomID]
	game := matchRoom.arenaGame
	sessionIDs := [2]string{matchRoom.order[0], matchRoom.order[1]}
	gameServer.mu.Unlock()
	var terminal *authoritativeArena.Result
	for tick := uint32(1); tick <= authoritativeArena.MaxTicks; tick++ {
		gameServer.mu.Lock()
		if tick <= 12 {
			for slot, sessionID := range sessionIDs {
				action := "east"
				if slot == 1 {
					action = "west"
				}
				if err := game.QueueInput(sessionID, authoritativeArena.Input{InputID: tick, Action: action}); err != nil {
					gameServer.mu.Unlock()
					t.Fatal(err)
				}
			}
		}
		snapshot, result := game.Step()
		recordArenaReplaySnapshot(matchRoom, snapshot, result)
		if result != nil {
			terminal = result
			matchRoom.arenaReplayChecked = true
			matchRoom.arenaReplayVerified = verifyArenaReplay(matchRoom, snapshot, result)
		}
		gameServer.mu.Unlock()
		if result != nil {
			break
		}
	}
	if terminal == nil || terminal.Outcome != "timeout" || !matchRoom.arenaReplayVerified {
		t.Fatalf("server should verify the terminal command log before exposing replay: result=%+v verified=%v", terminal, matchRoom.arenaReplayVerified)
	}
	request := func(sequence uint32, stream string, start int) {
		t.Helper()
		time.Sleep(10 * time.Millisecond) // stay below the lobby's 120-message/sec refill rate.
		payload := mustJSON(t, map[string]any{"room_id": roomID, "stream": stream, "start": start})
		writeTestFrame(t, host, protocol.Frame{Version: protocol.Version, Kind: 15, Sequence: sequence, Payload: payload})
	}
	requestSequence := uint32(4)
	request(requestSequence, "frames", 0)
	requestSequence++
	manifestFrame, firstPageFrame := readFrame(t, host), readFrame(t, host)
	var manifest arenaReplayManifest
	var firstPage arenaReplayPage
	if manifestFrame.Kind != 16 || json.Unmarshal(manifestFrame.Payload, &manifest) != nil || !manifest.Verified || manifest.RoomID != roomID || manifest.Outcome != "timeout" || manifest.StateHash != terminal.StateHash || manifest.CommandCount != 24 || manifest.FrameRate != 10 || firstPageFrame.Kind != 17 || json.Unmarshal(firstPageFrame.Payload, &firstPage) != nil || len(firstPage.Frames) == 0 {
		t.Fatalf("replay manifest and first snapshot page should be verified and well formed: manifest=%+v page=%+v", manifestFrame, firstPageFrame)
	}
	frames := append([]authoritativeArena.Snapshot(nil), firstPage.Frames...)
	for len(frames) < manifest.FrameCount {
		request(requestSequence, "frames", len(frames))
		requestSequence++
		frame := readFrame(t, host)
		var page arenaReplayPage
		if frame.Kind != 17 || json.Unmarshal(frame.Payload, &page) != nil || page.Start != len(frames) || page.Total != manifest.FrameCount || len(page.Frames) == 0 {
			t.Fatalf("replay frame page should be contiguous and bounded: %+v", frame)
		}
		frames = append(frames, page.Frames...)
	}
	if len(frames) != manifest.FrameCount || frames[0].Tick != 0 || frames[len(frames)-1].Tick != manifest.FinalTick || frames[len(frames)-1].StateHash != manifest.StateHash {
		t.Fatalf("replay frame stream should include initial and verified terminal states: frames=%d manifest=%+v last=%+v", len(frames), manifest, frames[len(frames)-1])
	}
	request(requestSequence, "commands", 0)
	requestSequence++
	firstCommandFrame := readFrame(t, host)
	var commandPage arenaReplayCommandPage
	if firstCommandFrame.Kind != 18 || json.Unmarshal(firstCommandFrame.Payload, &commandPage) != nil || len(commandPage.Commands) == 0 {
		t.Fatalf("replay command stream should begin with accepted inputs: %+v", firstCommandFrame)
	}
	commands := append([]authoritativeArena.Command(nil), commandPage.Commands...)
	for len(commands) < manifest.CommandCount {
		request(requestSequence, "commands", len(commands))
		requestSequence++
		frame := readFrame(t, host)
		var page struct {
			RoomID   string                       `json:"room_id"`
			Start    int                          `json:"start"`
			Total    int                          `json:"total"`
			Commands []authoritativeArena.Command `json:"commands"`
		}
		if frame.Kind != 18 || json.Unmarshal(frame.Payload, &page) != nil || page.Start != len(commands) || page.Total != manifest.CommandCount || len(page.Commands) == 0 {
			t.Fatalf("replay command page should be contiguous and bounded: %+v", frame)
		}
		commands = append(commands, page.Commands...)
	}
	if len(commands) != manifest.CommandCount || commands[0].Tick != 1 || commands[len(commands)-1].Tick != 12 {
		t.Fatalf("downloaded replay should contain the accepted command log: count=%d first=%+v last=%+v", len(commands), commands[0], commands[len(commands)-1])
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
	gameServer.coopReconnectGrace = 0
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
	pauseNotice := readFrame(t, guest)
	if pauseNotice.Kind != 6 {
		t.Fatalf("disconnect should first pause the match: %+v", pauseNotice)
	}
	gameServer.TickOnce()
	if terminalSnapshot := readFrame(t, guest); terminalSnapshot.Kind != 10 {
		t.Fatalf("grace expiry should publish the final snapshot before result: %+v", terminalSnapshot)
	}
	aborted := readFrame(t, guest)
	if aborted.Kind != 11 || !strings.Contains(string(aborted.Payload), "aborted") {
		t.Fatalf("disconnect should end the cooperative session without a reward: %+v", aborted)
	}
}

func TestAuthoritativeCoopReconnectRestoresPausedMatchAndRotatesToken(t *testing.T) {
	gameServer := NewServer()
	gameServer.seedSource = func() (uint64, error) { return 0x5eed1234, nil }
	gameServer.coopReconnectGrace = time.Second
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host := dialAndHello(t, url, "coop-reconnect-host")
	guest := dialAndHello(t, url, "coop-reconnect-guest")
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
	if update := readFrame(t, host); update.Kind != 5 {
		t.Fatalf("expected room update, got %+v", update)
	}
	writeTestFrame(t, host, protocol.Frame{Version: 2, Kind: 8, Sequence: 3, Payload: []byte("{}")})
	hostStarted, guestStarted := readFrame(t, host), readFrame(t, guest)
	var startData struct {
		ReconnectToken string `json:"reconnect_token"`
	}
	if hostStarted.Kind != 8 || guestStarted.Kind != 8 || json.Unmarshal(hostStarted.Payload, &startData) != nil || len(startData.ReconnectToken) != 32 {
		t.Fatalf("co-op start should issue reconnect tokens: host=%+v guest=%+v", hostStarted, guestStarted)
	}
	inputPayload, _ := json.Marshal(cooperative.Input{InputID: 1, Action: "east"})
	writeTestFrame(t, host, protocol.Frame{Version: 2, Kind: 9, Sequence: 4, Payload: inputPayload})
	waitQueuedInputs(t, gameServer, roomInfo.RoomID, [2]uint32{1, 0})
	gameServer.TickOnce()
	gameServer.mu.Lock()
	before := gameServer.rooms[roomInfo.RoomID].game.Snapshot()
	gameServer.mu.Unlock()
	_ = host.CloseNow()
	pausedNotice := readFrame(t, guest)
	if pausedNotice.Kind != 6 || !bytes.Contains(pausedNotice.Payload, []byte("opponent_disconnected")) {
		t.Fatalf("remaining peer should be notified of pause: %+v", pausedNotice)
	}
	gameServer.TickOnce()
	gameServer.mu.Lock()
	paused := gameServer.rooms[roomInfo.RoomID].game.Snapshot()
	gameServer.mu.Unlock()
	if paused.Tick != before.Tick || paused.StateHash != before.StateHash || paused.InputIDs != before.InputIDs {
		t.Fatalf("co-op state advanced while disconnected: before=%+v after=%+v", before, paused)
	}

	reconnected := dialAndHello(t, url, "coop-reconnect-returned")
	defer reconnected.CloseNow()
	resumePayload, _ := json.Marshal(map[string]string{"room_id": roomInfo.RoomID, "reconnect_token": startData.ReconnectToken})
	writeTestFrame(t, reconnected, protocol.Frame{Version: 2, Kind: 13, Sequence: 2, Payload: resumePayload})
	resumed := readFrame(t, reconnected)
	peerSnapshot := readFrame(t, guest)
	var resumedData struct {
		PlayerSlot     int                  `json:"player_slot"`
		ReconnectToken string               `json:"reconnect_token"`
		Snapshot       cooperative.Snapshot `json:"snapshot"`
	}
	if resumed.Kind != 14 || json.Unmarshal(resumed.Payload, &resumedData) != nil || resumedData.PlayerSlot != 0 || resumedData.ReconnectToken == startData.ReconnectToken || resumedData.Snapshot.Tick != before.Tick || resumedData.Snapshot.StateHash != before.StateHash || resumedData.Snapshot.InputIDs != before.InputIDs {
		t.Fatalf("resume should restore the same slot and authoritative state with a rotated token: %+v", resumed)
	}
	var peerState cooperative.Snapshot
	if peerSnapshot.Kind != 10 || json.Unmarshal(peerSnapshot.Payload, &peerState) != nil || peerState.Tick != before.Tick || peerState.StateHash != before.StateHash || peerState.InputIDs != before.InputIDs {
		t.Fatalf("remaining peer should receive the resumed shared snapshot: %+v", peerSnapshot)
	}
	secondInput, _ := json.Marshal(cooperative.Input{InputID: 2, Action: "south"})
	writeTestFrame(t, reconnected, protocol.Frame{Version: 2, Kind: 9, Sequence: 3, Payload: secondInput})
	waitQueuedInputs(t, gameServer, roomInfo.RoomID, [2]uint32{2, 0})
	replayClient := dialAndHello(t, url, "coop-reconnect-replay")
	defer replayClient.CloseNow()
	writeTestFrame(t, replayClient, protocol.Frame{Version: 2, Kind: 13, Sequence: 2, Payload: resumePayload})
	replayed := readFrame(t, replayClient)
	if replayed.Kind != 6 || !bytes.Contains(replayed.Payload, []byte("already used")) {
		t.Fatalf("old resume token must be rejected after rotation: %+v", replayed)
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
	var terminalWriteSequences [2]uint32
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
		if tick == finalTick {
			gameServer.mu.Lock()
			currentRoom := gameServer.rooms[roomID]
			for slot, sessionID := range currentRoom.order {
				terminalWriteSequences[slot] = gameServer.sessions[sessionID].writeSequence
			}
			gameServer.mu.Unlock()
		}
		gameServer.TickOnce()
		if tick == finalTick {
			gameServer.mu.Lock()
			currentRoom := gameServer.rooms[roomID]
			for slot, sessionID := range currentRoom.order {
				if gameServer.sessions[sessionID].writeSequence-terminalWriteSequences[slot] != 2 {
					gameServer.mu.Unlock()
					t.Fatalf("terminal arena tick should send exactly one snapshot and one result to slot %d", slot)
				}
			}
			gameServer.mu.Unlock()
		}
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

func TestAuthoritativeArenaReconnectRestoresPausedMatchAndRotatesToken(t *testing.T) {
	gameServer := NewServer()
	gameServer.arenaReconnectGrace = time.Second
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host, guest, roomID := createArenaRoom(t, url, "reconnect-host", "reconnect-guest")
	defer guest.CloseNow()
	start := sendAndRead(t, host, protocol.Frame{Version: protocol.Version3, Kind: 13, Sequence: 3, Payload: []byte("{}")})
	guestStart := readFrame(t, guest)
	if start.Kind != 13 || guestStart.Kind != 13 {
		t.Fatal("both participants must receive arena start before disconnect")
	}
	var hostStart struct {
		PlayerSlot     int                         `json:"player_slot"`
		ReconnectToken string                      `json:"reconnect_token"`
		Snapshot       authoritativeArena.Snapshot `json:"snapshot"`
	}
	if err := json.Unmarshal(start.Payload, &hostStart); err != nil || hostStart.PlayerSlot != 0 || len(hostStart.ReconnectToken) != 32 {
		t.Fatalf("arena start should issue a slot-bound reconnect token: %+v %v", hostStart, err)
	}
	_ = host.CloseNow()
	disconnected := readFrame(t, guest)
	if disconnected.Kind != 17 || !bytes.Contains(disconnected.Payload, []byte("opponent_disconnected")) {
		t.Fatalf("connected participant should be told the match is paused: %+v", disconnected)
	}
	waitArenaDisconnect(t, gameServer, roomID, 0)
	paused := gameServer.rooms[roomID].arenaGame.Snapshot()
	gameServer.TickOnce()
	gameServer.TickOnce()
	if resumedState := gameServer.rooms[roomID].arenaGame.Snapshot(); resumedState != paused {
		t.Fatalf("arena simulation advanced during reconnect grace: before=%+v after=%+v", paused, resumedState)
	}

	reconnected := dialAndHello(t, url, "reconnected-host")
	defer reconnected.CloseNow()
	resumePayload, _ := json.Marshal(map[string]string{"room_id": roomID, "reconnect_token": hostStart.ReconnectToken})
	writeTestFrame(t, reconnected, protocol.Frame{Version: protocol.Version3, Kind: 18, Sequence: 2, Payload: resumePayload})
	resumeResult := readFrame(t, reconnected)
	var resumed struct {
		PlayerSlot     int                         `json:"player_slot"`
		ReconnectToken string                      `json:"reconnect_token"`
		Snapshot       authoritativeArena.Snapshot `json:"snapshot"`
	}
	if resumeResult.Kind != 19 || json.Unmarshal(resumeResult.Payload, &resumed) != nil || resumed.PlayerSlot != 0 || len(resumed.ReconnectToken) != 32 || resumed.ReconnectToken == hostStart.ReconnectToken || resumed.Snapshot != paused {
		t.Fatalf("resume should restore the same fighter state and rotate its token: frame=%+v resumed=%+v", resumeResult, resumed)
	}
	peerSnapshot := readFrame(t, guest)
	if peerSnapshot.Kind != 15 || !bytes.Contains(peerSnapshot.Payload, []byte(paused.StateHash)) {
		t.Fatalf("connected peer should receive the resumed authoritative state: %+v", peerSnapshot)
	}
	replay := dialAndHello(t, url, "reconnect-token-replay")
	defer replay.CloseNow()
	replayPayload, _ := json.Marshal(map[string]string{"room_id": roomID, "reconnect_token": hostStart.ReconnectToken})
	replayed := sendAndRead(t, replay, protocol.Frame{Version: protocol.Version3, Kind: 18, Sequence: 2, Payload: replayPayload})
	if replayed.Kind != 17 || !bytes.Contains(replayed.Payload, []byte("invalid, expired, or already used")) {
		t.Fatalf("rotated arena reconnect token should reject replay: %+v", replayed)
	}
	writeTestFrame(t, reconnected, protocol.Frame{Version: protocol.Version3, Kind: 14, Sequence: 3, Payload: mustJSON(t, map[string]any{"input_id": 1, "action": "east"})})
	waitQueuedArenaInputs(t, gameServer, roomID, [2]uint32{1, 0})
	gameServer.TickOnce()
	if next := gameServer.rooms[roomID].arenaGame.Snapshot(); next.Tick != paused.Tick+1 || next.Fighters[0].X <= paused.Fighters[0].X {
		t.Fatalf("rebound session could not continue the same fighter: paused=%+v next=%+v", paused, next)
	}
}

func TestAuthoritativeArenaReconnectWindowExpiryAborts(t *testing.T) {
	gameServer := NewServer()
	gameServer.arenaReconnectGrace = 5 * time.Millisecond
	httpServer := httptest.NewServer(gameServer.Handler())
	t.Cleanup(httpServer.Close)
	url := "ws" + strings.TrimPrefix(httpServer.URL, "http") + "/ws"
	host, guest, roomID := createArenaRoom(t, url, "expiry-host", "expiry-guest")
	defer guest.CloseNow()
	start := sendAndRead(t, host, protocol.Frame{Version: protocol.Version3, Kind: 13, Sequence: 3, Payload: []byte("{}")})
	readFrame(t, guest)
	var startData struct {
		ReconnectToken string `json:"reconnect_token"`
	}
	if err := json.Unmarshal(start.Payload, &startData); err != nil || len(startData.ReconnectToken) != 32 {
		t.Fatalf("arena start token missing: %+v %v", startData, err)
	}
	_ = host.CloseNow()
	if notification := readFrame(t, guest); notification.Kind != 17 {
		t.Fatalf("peer disconnect notification missing: %+v", notification)
	}
	waitArenaDisconnect(t, gameServer, roomID, 0)
	time.Sleep(10 * time.Millisecond)
	gameServer.TickOnce()
	abortedSnapshot := readFrame(t, guest)
	result := readFrame(t, guest)
	var terminal authoritativeArena.Result
	if abortedSnapshot.Kind != 15 || !bytes.Contains(abortedSnapshot.Payload, []byte(`"status":"aborted"`)) || result.Kind != 16 || json.Unmarshal(result.Payload, &terminal) != nil || terminal.Outcome != "aborted" {
		t.Fatalf("expired reconnect grace should broadcast aborted state/result: snapshot=%+v result=%+v", abortedSnapshot, result)
	}
	replay := dialAndHello(t, url, "expired-reconnect")
	defer replay.CloseNow()
	payload, _ := json.Marshal(map[string]string{"room_id": roomID, "reconnect_token": startData.ReconnectToken})
	rejected := sendAndRead(t, replay, protocol.Frame{Version: protocol.Version3, Kind: 18, Sequence: 2, Payload: payload})
	if rejected.Kind != 17 || !bytes.Contains(rejected.Payload, []byte("not available")) {
		t.Fatalf("expired match token should no longer resume: %+v", rejected)
	}
}

func waitArenaDisconnect(t *testing.T, server *Server, roomID string, slot int) {
	t.Helper()
	deadline := time.Now().Add(time.Second)
	for time.Now().Before(deadline) {
		server.mu.Lock()
		current := server.rooms[roomID]
		waiting := current != nil && !current.arenaDisconnectedUntil[slot].IsZero()
		server.mu.Unlock()
		if waiting {
			return
		}
		time.Sleep(time.Millisecond)
	}
	t.Fatalf("arena slot %d did not enter reconnect grace", slot)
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
	gameServer.coopReconnectGrace = 0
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
	pauseNotice := readFrame(t, guest)
	if pauseNotice.Kind != 6 {
		t.Fatalf("disconnect should pause before grace expiry: %+v", pauseNotice)
	}
	gameServer.TickOnce()
	if terminalSnapshot := readFrame(t, guest); terminalSnapshot.Kind != 10 {
		t.Fatalf("grace expiry should publish the final snapshot before result: %+v", terminalSnapshot)
	}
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
