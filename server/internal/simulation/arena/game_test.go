package arena

import (
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"testing"
)

var testSessions = [2]string{"session-blue", "session-red"}
var testCreatures = [2]string{"ember_fox", "moss_badger"}

func newTestGame(t *testing.T) *Game {
	t.Helper()
	game, err := NewGame(41, testSessions, testCreatures)
	if err != nil {
		t.Fatal(err)
	}
	return game
}

func queueAndStep(t *testing.T, game *Game, ids [2]uint32, actions [2]string) Snapshot {
	t.Helper()
	for slot, action := range actions {
		if err := game.QueueInput(testSessions[slot], Input{InputID: ids[slot], Action: action}); err != nil {
			t.Fatalf("queue slot %d: %v", slot, err)
		}
	}
	snapshot, _ := game.Step()
	return snapshot
}

func TestNewGameRequiresUniqueSessionsAndApprovedCreatures(t *testing.T) {
	if _, err := NewGame(1, [2]string{"same", "same"}, testCreatures); err == nil {
		t.Fatal("same session must not own both fighter slots")
	}
	if _, err := NewGame(1, testSessions, [2]string{"client_authored_godbeast", "moss_badger"}); err == nil {
		t.Fatal("client-selected stats/unknown creature must not enter the approved roster")
	}
	game := newTestGame(t)
	if game.fighters[0].HP != 100 || game.fighters[0].X != 180*FixedScale || game.fighters[1].X != 460*FixedScale {
		t.Fatalf("unexpected authoritative start state: %+v", game.fighters)
	}
}

func TestApprovedProfilesMatchProjectRoster(t *testing.T) {
	data, err := os.ReadFile(filepath.Join("..", "..", "..", "..", "content", "arena_roster.json"))
	if err != nil {
		t.Fatal(err)
	}
	var catalog struct {
		Fighters []struct {
			ID            string `json:"id"`
			MaxHP         int16  `json:"max_hp"`
			MaxEnergy     int32  `json:"max_energy"`
			Speed         int32  `json:"speed"`
			Reach         int32  `json:"reach"`
			BaseDamage    int16  `json:"base_damage"`
			SpecialDamage int16  `json:"special_damage"`
		} `json:"fighters"`
	}
	if err := json.Unmarshal(data, &catalog); err != nil {
		t.Fatal(err)
	}
	if len(catalog.Fighters) < 4 {
		t.Fatalf("project roster has only %d entries", len(catalog.Fighters))
	}
	for _, fighter := range catalog.Fighters[:4] {
		got, ok := approvedProfile(fighter.ID)
		if !ok || got.maxHP != fighter.MaxHP || got.maxEnergy != fighter.MaxEnergy*1_000 || got.speed != fighter.Speed || got.reach != fighter.Reach || got.baseDamage != fighter.BaseDamage || got.special != fighter.SpecialDamage {
			t.Errorf("server profile for %s is not synchronized with project content: %+v vs %+v", fighter.ID, got, fighter)
		}
	}
}

func TestInputOwnershipSequenceAndOneCommandPerTick(t *testing.T) {
	game := newTestGame(t)
	if err := game.QueueInput("unknown-session", Input{InputID: 1, Action: "east"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("unknown session accepted: %v", err)
	}
	if err := game.QueueInput(testSessions[0], Input{InputID: 1, Action: "teleport"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("unknown action accepted: %v", err)
	}
	if err := game.QueueInput(testSessions[0], Input{InputID: 2, Action: "east"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("input sequence gap accepted: %v", err)
	}
	if err := game.QueueInput(testSessions[0], Input{InputID: 1, Action: "east"}); err != nil {
		t.Fatal(err)
	}
	if err := game.QueueInput(testSessions[0], Input{InputID: 2, Action: "east"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("second same-tick command accepted: %v", err)
	}
	before := game.fighters[0].X
	game.Step()
	if game.fighters[0].X <= before || game.fighters[0].InputID != 1 {
		t.Fatal("accepted owned input did not move its fighter")
	}
	if err := game.QueueInput(testSessions[0], Input{InputID: 1, Action: "east"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("replayed sequence accepted: %v", err)
	}
}

func TestRebindSessionPreservesFighterStateAndInputSequence(t *testing.T) {
	game := newTestGame(t)
	if err := game.QueueInput(testSessions[0], Input{InputID: 1, Action: "east"}); err != nil {
		t.Fatal(err)
	}
	before, _ := game.Step()
	if err := game.RebindSession(testSessions[0], "reconnected-session"); err != nil {
		t.Fatal(err)
	}
	if after := game.Snapshot(); after != before {
		t.Fatalf("session rebind changed authoritative combat state: before=%+v after=%+v", before, after)
	}
	if err := game.QueueInput(testSessions[0], Input{InputID: 2, Action: "east"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("disconnected session retained fighter ownership: %v", err)
	}
	if err := game.QueueInput("reconnected-session", Input{InputID: 2, Action: "east"}); err != nil {
		t.Fatalf("reconnected session did not inherit slot sequence: %v", err)
	}
}

func TestMovementBoundsGuardAndHeavyDamage(t *testing.T) {
	game := newTestGame(t)
	game.fighters[0].X = 300 * FixedScale
	game.fighters[1].X = 350 * FixedScale
	game.fighters[0].Facing = 1
	game.fighters[1].Facing = -1
	queueAndStep(t, game, [2]uint32{1, 1}, [2]string{"light", "guard"})
	if game.fighters[1].HP != 96 {
		t.Fatalf("front guard should reduce a 13-point hit to 4; hp=%d", game.fighters[1].HP)
	}
	for tick := uint32(2); tick <= 25; tick++ {
		queueAndStep(t, game, [2]uint32{tick, tick}, [2]string{"wait", "wait"})
	}
	queueAndStep(t, game, [2]uint32{26, 26}, [2]string{"heavy", "wait"})
	if game.fighters[1].HP != 77 {
		t.Fatalf("heavy should deal 1.5x base damage; hp=%d", game.fighters[1].HP)
	}
	game.fighters[0].X = ArenaRight
	for tick := uint32(27); tick <= 45; tick++ {
		game.QueueInput(testSessions[0], Input{InputID: tick, Action: "east"})
		game.QueueInput(testSessions[1], Input{InputID: tick, Action: "wait"})
		game.Step()
	}
	if game.fighters[0].X != ArenaRight {
		t.Fatalf("fighter crossed arena boundary: %d", game.fighters[0].X)
	}
}

func TestSpecialCostDashInvulnerabilityAndCooldown(t *testing.T) {
	game := newTestGame(t)
	game.fighters[0].X = 300 * FixedScale
	game.fighters[1].X = 350 * FixedScale
	game.fighters[0].Facing = 1
	game.fighters[1].Facing = -1
	queueAndStep(t, game, [2]uint32{1, 1}, [2]string{"special", "wait"})
	if game.fighters[0].Energy >= 100_000 || game.fighters[1].HP != 76 {
		t.Fatalf("special should cost 30 energy and deal roster damage: energy=%d target hp=%d", game.fighters[0].Energy, game.fighters[1].HP)
	}
	queueAndStep(t, game, [2]uint32{2, 2}, [2]string{"wait", "dash"})
	if game.fighters[1].DashCooldown == 0 || game.fighters[1].Invulnerability == 0 {
		t.Fatal("dash should set cooldown and invulnerability")
	}
	redHP := game.fighters[1].HP
	queueAndStep(t, game, [2]uint32{3, 3}, [2]string{"light", "dash"})
	if game.fighters[1].HP != redHP {
		t.Fatalf("dash invulnerability should suppress simultaneous attack: hp %d -> %d", redHP, game.fighters[1].HP)
	}
	redX := game.fighters[1].X
	game.QueueInput(testSessions[1], Input{InputID: 4, Action: "dash"})
	game.Step()
	if game.fighters[1].X != redX {
		t.Fatal("dash cooldown should prevent repeated dash movement")
	}
}

func TestSimultaneousKnockoutIsDraw(t *testing.T) {
	game := newTestGame(t)
	game.fighters[0].X, game.fighters[1].X = 300*FixedScale, 350*FixedScale
	game.fighters[0].Facing, game.fighters[1].Facing = 1, -1
	game.fighters[0].HP, game.fighters[1].HP = 14, 13
	_, result := func() (Snapshot, *Result) {
		for slot, action := range [2]string{"light", "light"} {
			if err := game.QueueInput(testSessions[slot], Input{InputID: 1, Action: action}); err != nil {
				t.Fatal(err)
			}
		}
		return game.Step()
	}()
	if result == nil || result.Outcome != "draw" || result.WinnerSlot != -1 {
		t.Fatalf("simultaneous knockout should be an authoritative draw: %+v", result)
	}
}

func TestReplayReproducesMixedActionsAndStateHash(t *testing.T) {
	game := newTestGame(t)
	for tick := uint64(1); tick <= 90; tick++ {
		actions := [2]string{"wait", "wait"}
		if tick%7 == 0 {
			actions = [2]string{"north", "south"}
		} else if tick%11 == 0 {
			actions = [2]string{"east", "west"}
		} else if tick%19 == 0 {
			actions = [2]string{"dash", "guard"}
		}
		queueAndStep(t, game, [2]uint32{uint32(tick), uint32(tick)}, actions)
	}
	replayed, err := Replay(41, testSessions, testCreatures, game.Commands(), 90)
	if err != nil {
		t.Fatal(err)
	}
	if replayed.StateHash != game.StateHash() || replayed.Fighters != game.fighters {
		t.Fatalf("replay diverged: got %s, want %s", replayed.StateHash, game.StateHash())
	}
	if _, err := Replay(41, testSessions, testCreatures, game.Commands(), MaxTicks+1); err == nil {
		t.Fatal("replay beyond match tick budget accepted")
	}
}

func TestReplayWithAbortReproducesDisconnectedTerminalState(t *testing.T) {
	seed := uint64(0x9911)
	ids := [2]string{"abort-replay-slot-0", "abort-replay-slot-1"}
	creatures := [2]string{"river_otter", "amber_beetle"}
	game, err := NewGame(seed, ids, creatures)
	if err != nil {
		t.Fatal(err)
	}
	for tick := 0; tick < 24; tick++ {
		if _, result := game.Step(); result != nil {
			t.Fatalf("unexpected terminal match before disconnect: %+v", result)
		}
	}
	game.Abort()
	got := game.Snapshot()
	gotSeed, gotCreatures, commands := game.ReplayData()
	replayed, err := ReplayWithAbort(gotSeed, ids, gotCreatures, commands, got.Tick, true)
	if err != nil {
		t.Fatal(err)
	}
	if replayed != got {
		t.Fatalf("aborted replay diverged: got=%+v want=%+v", replayed, got)
	}
}

func TestTimeoutProducesTerminalResult(t *testing.T) {
	game := newTestGame(t)
	var result *Result
	for range MaxTicks {
		_, result = game.Step()
	}
	if result == nil || result.Outcome != "timeout" || result.WinnerSlot != -1 || result.Tick != MaxTicks {
		t.Fatalf("expected tied timeout result: %+v", result)
	}
}

func TestDisconnectAbortProducesTerminalResultAndRejectsFurtherInput(t *testing.T) {
	game := newTestGame(t)
	if err := game.QueueInput(testSessions[0], Input{InputID: 1, Action: "east"}); err != nil {
		t.Fatal(err)
	}
	game.Abort()
	if game.Status() != "aborted" || game.Result() == nil || game.Result().WinnerSlot != -1 {
		t.Fatalf("disconnect should create a terminal no-winner result: %+v", game.Result())
	}
	if err := game.QueueInput(testSessions[1], Input{InputID: 1, Action: "west"}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("input accepted after abort: %v", err)
	}
}
