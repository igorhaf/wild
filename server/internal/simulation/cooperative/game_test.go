package cooperative

import (
	"errors"
	"testing"
)

func TestSeededWorldAndHashAreDeterministic(t *testing.T) {
	players := [2]string{"session-a", "session-b"}
	first, err := NewGame(0x123456789abcdef0, players)
	if err != nil {
		t.Fatal(err)
	}
	second, err := NewGame(0x123456789abcdef0, players)
	if err != nil {
		t.Fatal(err)
	}
	if first.StateHash() != second.StateHash() || first.Snapshot().Seed != second.Snapshot().Seed {
		t.Fatal("same seed and participants must produce the same initial state")
	}
	for index := range first.seeds {
		if first.seeds[index] != second.seeds[index] {
			t.Fatalf("seed placement differs at index %d", index)
		}
	}
}

func TestInputOwnershipSequenceAndSingleInputPerTick(t *testing.T) {
	game, err := NewGame(7, [2]string{"session-a", "session-b"})
	if err != nil {
		t.Fatal(err)
	}
	if err := game.QueueInput("unknown", Input{InputID: 1, Action: "wait"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("unknown session input should be rejected: %v", err)
	}
	if err := game.QueueInput("session-a", Input{InputID: 2, Action: "wait"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("skipped input id should be rejected: %v", err)
	}
	if err := game.QueueInput("session-a", Input{InputID: 1, Action: "teleport"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("unknown action should be rejected: %v", err)
	}
	input := Input{InputID: 1, Action: "east"}
	if err := game.QueueInput("session-a", input); err != nil {
		t.Fatal(err)
	}
	if err := game.QueueInput("session-a", input); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("duplicate pending command should be rejected: %v", err)
	}
	snapshot, result := game.Step()
	if result != nil || snapshot.Tick != 1 || snapshot.Players[0].X != 1 || snapshot.InputIDs[0] != 1 {
		t.Fatalf("valid input was not applied on the next fixed tick: %+v", snapshot)
	}
	if err := game.QueueInput("session-a", input); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("replayed command id should be rejected: %v", err)
	}
}

func TestCooperativeObjectiveAndReplayHash(t *testing.T) {
	const seed = 0xfeedcafe1234
	players := [2]string{"host-session", "guest-session"}
	game, err := NewGame(seed, players)
	if err != nil {
		t.Fatal(err)
	}
	for game.status == "running" && game.tick < MaxTicks {
		for slot, sessionID := range players {
			action := routeAction(game.players[slot], game.seeds, slot)
			if err := game.QueueInput(sessionID, Input{InputID: game.nextInput[slot] + 1, Action: action}); err != nil {
				t.Fatal(err)
			}
		}
		game.Step()
	}
	if game.status != "success" || game.players[0].Collected == 0 || game.players[1].Collected == 0 {
		t.Fatalf("both animals must contribute to the shared objective, status=%s players=%+v", game.status, game.players)
	}
	replayed, err := Replay(seed, players, game.Commands())
	if err != nil {
		t.Fatal(err)
	}
	if replayed.StateHash != game.StateHash() || replayed.Status != "success" {
		t.Fatalf("replay hash mismatch: replay=%s live=%s", replayed.StateHash, game.StateHash())
	}
	if result := game.Result(); result == nil || result.Outcome != "success" || result.StateHash != game.StateHash() {
		t.Fatalf("terminal result should bind the final hash: %+v", result)
	}
}

func routeAction(player Player, seeds []Collectible, slot int) string {
	var target *Collectible
	for i := range seeds {
		if seeds[i].ID%2 == slot {
			target = &seeds[i]
			break
		}
	}
	if target == nil {
		return "wait"
	}
	if player.X < target.X {
		return "east"
	}
	if player.X > target.X {
		return "west"
	}
	if player.Y < target.Y {
		return "south"
	}
	if player.Y > target.Y {
		return "north"
	}
	return "wait"
}
