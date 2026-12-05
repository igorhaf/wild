package arena

import (
	"encoding/json"
	"testing"
)

func teamFixture(t *testing.T) (*TeamGame, [4]string, [4]string) {
	t.Helper()
	sessions := [4]string{"p0", "p1", "p2", "p3"}
	creatures := [4]string{"ember_fox", "moss_badger", "river_otter", "amber_beetle"}
	game, err := NewTeamGame(23, sessions, creatures)
	if err != nil {
		t.Fatal(err)
	}
	return game, sessions, creatures
}

func TestTeamGameAssignsFourStableOwnedSlots(t *testing.T) {
	game, sessions, _ := teamFixture(t)
	for slot, session := range sessions {
		if err := game.QueueInput(session, Input{InputID: 1, Action: "north"}); err != nil {
			t.Fatalf("slot %d input rejected: %v", slot, err)
		}
	}
	if err := game.QueueInput("p0", Input{InputID: 2, Action: "south"}); err == nil {
		t.Fatal("accepted a second command for the same slot in one tick")
	}
	if err := game.QueueInput("unknown", Input{InputID: 1, Action: "north"}); err == nil {
		t.Fatal("accepted input from a session without a slot")
	}
	snapshot, result := game.Step()
	if result != nil || len(snapshot.Fighters) != 4 {
		t.Fatalf("unexpected first tick: result=%v fighters=%d", result, len(snapshot.Fighters))
	}
	for slot, fighter := range snapshot.Fighters {
		if fighter.Slot != slot || fighter.Team != slot/2 || fighter.InputID != 1 || snapshot.InputIDs[slot] != 1 {
			t.Fatalf("unstable team slot %d: %+v", slot, fighter)
		}
	}
}

func TestTeamReplayReproducesHashAndTeamKnockout(t *testing.T) {
	game, sessions, creatures := teamFixture(t)
	for _, session := range sessions {
		if err := game.QueueInput(session, Input{InputID: 1, Action: "wait"}); err != nil {
			t.Fatal(err)
		}
	}
	snapshot, _ := game.Step()
	replayed, err := TeamReplay(23, sessions, creatures, game.Commands(), snapshot.Tick)
	if err != nil {
		t.Fatal(err)
	}
	if replayed.StateHash != snapshot.StateHash || replayed.Status != snapshot.Status {
		t.Fatalf("team replay diverged: replay=%s live=%s", replayed.StateHash, snapshot.StateHash)
	}

	game, sessions, _ = teamFixture(t)
	// Put all combatants in range with one HP so the first simultaneous tick
	// proves that team elimination resolves after every slot's attack.
	positions := [4]int32{250, 290, 251, 291}
	for slot := range game.fighters {
		game.fighters[slot].X = positions[slot] * FixedScale
		game.fighters[slot].Y = 240 * FixedScale
		game.fighters[slot].HP = 1
	}
	for _, session := range sessions {
		if err := game.QueueInput(session, Input{InputID: 1, Action: "light"}); err != nil {
			t.Fatal(err)
		}
	}
	snapshot, result := game.Step()
	if result == nil || result.Outcome != "draw" || result.WinnerTeam != -1 {
		t.Fatalf("expected simultaneous team knockout, got %+v", result)
	}
}

func TestTeamReplayRejectsInvalidSlotAndDuplicateOwnership(t *testing.T) {
	sessions := [4]string{"p0", "p1", "p2", "p3"}
	creatures := [4]string{"ember_fox", "moss_badger", "river_otter", "amber_beetle"}
	sessions[3] = sessions[0]
	if _, err := NewTeamGame(1, sessions, creatures); err == nil {
		t.Fatal("accepted duplicate session ownership")
	}
	sessions = [4]string{"p0", "p1", "p2", "p3"}
	if _, err := TeamReplay(1, sessions, creatures, []Command{{Tick: 1, Slot: 4, InputID: 1, Action: "light"}}, 1); err == nil {
		t.Fatal("accepted replay command with invalid slot")
	}
}

func TestTeamWireSnapshotFitsOneKiBFrame(t *testing.T) {
	game, _, _ := teamFixture(t)
	snapshot := game.Snapshot().Wire()
	snapshot.Tick = TeamTickLimit
	snapshot.StateHash = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
	for slot := range snapshot.Fighters {
		fighter := &snapshot.Fighters[slot]
		fighter.X, fighter.Y = ArenaRight, ArenaBottom
		fighter.HP, fighter.Energy = 100, 100_000
		fighter.Guarding = true
		snapshot.InputIDs[slot] = ^uint32(0)
	}
	encoded, err := json.Marshal(snapshot)
	if err != nil {
		t.Fatal(err)
	}
	if len(encoded) > 1024 {
		t.Fatalf("team wire snapshot exceeds one KiB: %d bytes", len(encoded))
	}
}

func TestTeamMatchCompletesAndReplaysFromAcceptedCommands(t *testing.T) {
	game, sessions, creatures := teamFixture(t)
	var result *TeamResult
	for tick := 1; tick <= 1200 && result == nil; tick++ {
		for slot, session := range sessions {
			if game.fighters[slot].HP == 0 {
				continue
			}
			action := "wait"
			target := game.nearestOpponent(slot)
			if target >= 0 {
				dx := game.fighters[target].X - game.fighters[slot].X
				dy := game.fighters[target].Y - game.fighters[slot].Y
				if dy > 24*FixedScale {
					action = "south"
				} else if dy < -24*FixedScale {
					action = "north"
				} else if dx > 84*FixedScale {
					action = "east"
				} else if dx < -84*FixedScale {
					action = "west"
				} else if game.fighters[slot].AttackCooldown == 0 {
					action = "light"
				}
			}
			if err := game.QueueInput(session, Input{InputID: uint32(tick), Action: action}); err != nil {
				t.Fatalf("tick %d slot %d: %v", tick, slot, err)
			}
		}
		_, result = game.Step()
	}
	if result == nil {
		t.Fatal("deterministic team match did not reach a terminal result within 1200 ticks")
	}
	final := game.Snapshot()
	replayed, err := TeamReplay(23, sessions, creatures, game.Commands(), final.Tick)
	if err != nil {
		t.Fatal(err)
	}
	if replayed != final {
		t.Fatalf("terminal replay mismatch: live=%s replay=%s", final.StateHash, replayed.StateHash)
	}
}
