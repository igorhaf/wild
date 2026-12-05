package lobby

import (
	"context"
	"encoding/json"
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
