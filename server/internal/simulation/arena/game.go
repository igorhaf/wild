// Package arena contains the first server-authoritative online combat ruleset.
package arena

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"sort"
)

const (
	RulesVersion       = "arena-duel-authority-v1"
	TickRate           = 60
	MaxTicks           = 90 * TickRate
	FixedScale   int32 = 1000
	ArenaLeft    int32 = 40 * FixedScale
	ArenaRight   int32 = 600 * FixedScale
	ArenaTop     int32 = 136 * FixedScale
	ArenaBottom  int32 = 332 * FixedScale
	SpecialCost  int32 = 30_000
)

var ErrInvalidInput = errors.New("invalid arena input")

// Profiles are compiled into the server. Clients choose IDs and cannot supply stats.
type profile struct {
	maxHP      int16
	maxEnergy  int32
	speed      int32
	reach      int32
	baseDamage int16
	special    int16
}

func approvedProfile(creatureID string) (profile, bool) {
	switch creatureID {
	case "ember_fox":
		return profile{maxHP: 100, maxEnergy: 100_000, speed: 170, reach: 96, baseDamage: 13, special: 24}, true
	case "moss_badger":
		return profile{maxHP: 100, maxEnergy: 100_000, speed: 145, reach: 90, baseDamage: 14, special: 22}, true
	case "river_otter":
		return profile{maxHP: 100, maxEnergy: 100_000, speed: 205, reach: 108, baseDamage: 11, special: 19}, true
	case "amber_beetle":
		return profile{maxHP: 100, maxEnergy: 100_000, speed: 132, reach: 100, baseDamage: 16, special: 27}, true
	default:
		return profile{}, false
	}
}

type Fighter struct {
	Slot            int    `json:"slot"`
	CreatureID      string `json:"creature_id"`
	X               int32  `json:"x"`
	Y               int32  `json:"y"`
	HP              int16  `json:"hp"`
	Energy          int32  `json:"energy"`
	Facing          int8   `json:"facing"`
	InputID         uint32 `json:"input_id"`
	Guarding        bool   `json:"guarding"`
	DashTicks       uint16 `json:"dash_ticks"`
	DashCooldown    uint16 `json:"dash_cooldown_ticks"`
	Invulnerability uint16 `json:"invulnerability_ticks"`
	AttackCooldown  uint16 `json:"attack_cooldown_ticks"`
	SpecialCooldown uint16 `json:"special_cooldown_ticks"`
	EnergyRemainder int32  `json:"energy_remainder"`
}

type Input struct {
	InputID uint32 `json:"input_id"`
	Action  string `json:"action"`
}

type Command struct {
	Tick    uint64 `json:"tick"`
	Slot    int    `json:"slot"`
	InputID uint32 `json:"input_id"`
	Action  string `json:"action"`
}

type Snapshot struct {
	RulesVersion string     `json:"rules_version"`
	Seed         string     `json:"seed"`
	Tick         uint64     `json:"tick"`
	Status       string     `json:"status"`
	Fighters     [2]Fighter `json:"fighters"`
	InputIDs     [2]uint32  `json:"input_ids"`
	StateHash    string     `json:"state_hash"`
}

type Result struct {
	RulesVersion string `json:"rules_version"`
	Seed         string `json:"seed"`
	Tick         uint64 `json:"tick"`
	Outcome      string `json:"outcome"`
	WinnerSlot   int    `json:"winner_slot"`
	StateHash    string `json:"state_hash"`
}

type Game struct {
	seed       uint64
	tick       uint64
	status     string
	fighters   [2]Fighter
	profiles   [2]profile
	sessionIDs [2]string
	nextInput  [2]uint32
	pending    [2]*Input
	commands   []Command
}

func NewGame(seed uint64, sessionIDs [2]string, creatureIDs [2]string) (*Game, error) {
	if sessionIDs[0] == "" || sessionIDs[1] == "" || sessionIDs[0] == sessionIDs[1] {
		return nil, errors.New("arena requires two distinct sessions")
	}
	profiles := [2]profile{}
	for slot, creatureID := range creatureIDs {
		value, ok := approvedProfile(creatureID)
		if !ok {
			return nil, fmt.Errorf("creature %q is not in the approved arena roster", creatureID)
		}
		profiles[slot] = value
	}
	if seed == 0 {
		seed = 0x9e3779b97f4a7c15
	}
	game := &Game{seed: seed, status: "running", profiles: profiles, sessionIDs: sessionIDs}
	game.fighters = [2]Fighter{
		{Slot: 0, CreatureID: creatureIDs[0], X: 180 * FixedScale, Y: 270 * FixedScale, HP: profiles[0].maxHP, Energy: profiles[0].maxEnergy, Facing: 1},
		{Slot: 1, CreatureID: creatureIDs[1], X: 460 * FixedScale, Y: 270 * FixedScale, HP: profiles[1].maxHP, Energy: profiles[1].maxEnergy, Facing: -1},
	}
	return game, nil
}

// QueueInput accepts one strictly sequenced command per session for the next tick.
func (g *Game) QueueInput(sessionID string, input Input) error {
	if g.status != "running" || input.InputID == 0 || !validAction(input.Action) {
		return ErrInvalidInput
	}
	slot := -1
	for index, id := range g.sessionIDs {
		if id == sessionID {
			slot = index
			break
		}
	}
	if slot < 0 || input.InputID != g.nextInput[slot]+1 || g.pending[slot] != nil {
		return ErrInvalidInput
	}
	copy := input
	g.pending[slot] = &copy
	g.nextInput[slot] = input.InputID
	return nil
}

// RebindSession preserves a fighter slot after a reconnect without changing combat state.
func (g *Game) RebindSession(previousID, nextID string) error {
	if g.status != "running" || previousID == "" || nextID == "" || previousID == nextID {
		return errors.New("arena session cannot be rebound")
	}
	for _, id := range g.sessionIDs {
		if id == nextID {
			return errors.New("new arena session already owns a fighter slot")
		}
	}
	for slot, id := range g.sessionIDs {
		if id == previousID {
			g.sessionIDs[slot] = nextID
			return nil
		}
	}
	return errors.New("previous arena session does not own a fighter slot")
}

// Step advances one deterministic authoritative 1/60-second arena tick.
func (g *Game) Step() (Snapshot, *Result) {
	if g.status != "running" {
		return g.Snapshot(), g.result()
	}
	g.tick++
	var actions [2]string
	for slot := range g.fighters {
		fighter := &g.fighters[slot]
		fighter.Guarding = false
		if fighter.DashTicks > 0 {
			fighter.DashTicks--
		}
		if fighter.DashCooldown > 0 {
			fighter.DashCooldown--
		}
		if fighter.Invulnerability > 0 {
			fighter.Invulnerability--
		}
		if fighter.AttackCooldown > 0 {
			fighter.AttackCooldown--
		}
		if fighter.SpecialCooldown > 0 {
			fighter.SpecialCooldown--
		}
		if input := g.pending[slot]; input != nil {
			actions[slot] = input.Action
			fighter.InputID = input.InputID
			g.commands = append(g.commands, Command{Tick: g.tick, Slot: slot, InputID: input.InputID, Action: input.Action})
			g.pending[slot] = nil
		}
	}

	// Resolve defense and movement for both slots before either attack is evaluated.
	for slot, action := range actions {
		fighter := &g.fighters[slot]
		switch action {
		case "guard":
			fighter.Guarding = fighter.HP > 0
		case "north":
			fighter.Y -= movementPerTick(g.profiles[slot].speed)
		case "south":
			fighter.Y += movementPerTick(g.profiles[slot].speed)
		case "east":
			fighter.Facing = 1
			fighter.X += movementPerTick(g.profiles[slot].speed)
		case "west":
			fighter.Facing = -1
			fighter.X -= movementPerTick(g.profiles[slot].speed)
		case "dash":
			if fighter.HP > 0 && fighter.DashCooldown == 0 {
				fighter.DashTicks = 14
				fighter.DashCooldown = 48
				fighter.Invulnerability = 13
				fighter.X += int32(fighter.Facing) * 16 * FixedScale
			}
		}
		fighter.X = clamp(fighter.X, ArenaLeft, ArenaRight)
		fighter.Y = clamp(fighter.Y, ArenaTop, ArenaBottom)
	}
	if g.fighters[0].X < g.fighters[1].X {
		g.fighters[0].Facing, g.fighters[1].Facing = 1, -1
	} else if g.fighters[0].X > g.fighters[1].X {
		g.fighters[0].Facing, g.fighters[1].Facing = -1, 1
	}

	var damage [2]int16
	for slot, action := range actions {
		attacker := &g.fighters[slot]
		targetSlot := 1 - slot
		target := &g.fighters[targetSlot]
		if attacker.HP <= 0 || target.HP <= 0 || attacker.AttackCooldown > 0 {
			continue
		}
		profile := g.profiles[slot]
		var amount int16
		switch action {
		case "light":
			amount = profile.baseDamage
			attacker.AttackCooldown = 24
		case "heavy":
			amount = profile.baseDamage * 3 / 2
			attacker.AttackCooldown = 38
		case "special":
			if attacker.Energy < SpecialCost || attacker.SpecialCooldown > 0 {
				continue
			}
			attacker.Energy -= SpecialCost
			attacker.SpecialCooldown = 72
			amount = profile.special
		default:
			continue
		}
		if abs32(attacker.X-target.X) > profile.reach*FixedScale || abs32(attacker.Y-target.Y) > 42*FixedScale || int8(sign32(target.X-attacker.X)) != attacker.Facing {
			continue
		}
		if target.Invulnerability > 0 {
			continue
		}
		if target.Guarding && int8(sign32(attacker.X-target.X)) == target.Facing {
			amount = (amount + 3) / 4
		}
		damage[targetSlot] += amount
	}
	for slot, amount := range damage {
		if amount > 0 {
			g.fighters[slot].HP -= amount
			if g.fighters[slot].HP < 0 {
				g.fighters[slot].HP = 0
			}
		}
	}
	for slot := range g.fighters {
		fighter := &g.fighters[slot]
		if fighter.HP > 0 && fighter.Energy < g.profiles[slot].maxEnergy {
			fighter.EnergyRemainder += 5_000
			if fighter.EnergyRemainder >= TickRate*1_000 {
				fighter.Energy += fighter.EnergyRemainder / (TickRate * 1_000) * 1_000
				fighter.EnergyRemainder %= TickRate * 1_000
				if fighter.Energy > g.profiles[slot].maxEnergy {
					fighter.Energy = g.profiles[slot].maxEnergy
				}
			}
		}
	}
	if g.fighters[0].HP == 0 && g.fighters[1].HP == 0 {
		g.status = "draw"
	} else if g.fighters[0].HP == 0 {
		g.status = "slot_1_wins"
	} else if g.fighters[1].HP == 0 {
		g.status = "slot_0_wins"
	} else if g.tick >= MaxTicks {
		g.status = "timeout"
	}
	snapshot := g.Snapshot()
	return snapshot, g.result()
}

func (g *Game) Snapshot() Snapshot {
	snapshot := Snapshot{RulesVersion: RulesVersion, Seed: fmt.Sprintf("%016x", g.seed), Tick: g.tick, Status: g.status, Fighters: g.fighters, InputIDs: g.nextInput}
	snapshot.StateHash = g.StateHash()
	return snapshot
}

func (g *Game) StateHash() string {
	state := struct {
		RulesVersion string     `json:"rules_version"`
		Seed         uint64     `json:"seed"`
		Tick         uint64     `json:"tick"`
		Status       string     `json:"status"`
		Fighters     [2]Fighter `json:"fighters"`
		InputIDs     [2]uint32  `json:"input_ids"`
	}{RulesVersion, g.seed, g.tick, g.status, g.fighters, g.nextInput}
	encoded, _ := json.Marshal(state)
	digest := sha256.Sum256(encoded)
	return hex.EncodeToString(digest[:])
}

func (g *Game) Status() string      { return g.status }
func (g *Game) Commands() []Command { return append([]Command(nil), g.commands...) }

// ReplayData exports only deterministic public match inputs, never session credentials.
func (g *Game) ReplayData() (uint64, [2]string, []Command) {
	creatureIDs := [2]string{g.fighters[0].CreatureID, g.fighters[1].CreatureID}
	return g.seed, creatureIDs, g.Commands()
}

func (g *Game) Result() *Result { return g.result() }

func (g *Game) Abort() {
	if g.status == "running" {
		g.status = "aborted"
		g.pending = [2]*Input{}
	}
}

func Replay(seed uint64, sessionIDs [2]string, creatureIDs [2]string, commands []Command, finalTick uint64) (Snapshot, error) {
	game, err := replayGame(seed, sessionIDs, creatureIDs, commands, finalTick)
	if err != nil {
		return Snapshot{}, err
	}
	return game.Snapshot(), nil
}

// ReplayWithAbort reproduces a server-terminated match by applying the abort at
// the same final tick after replaying every accepted player command.
func ReplayWithAbort(seed uint64, sessionIDs [2]string, creatureIDs [2]string, commands []Command, finalTick uint64, aborted bool) (Snapshot, error) {
	game, err := replayGame(seed, sessionIDs, creatureIDs, commands, finalTick)
	if err != nil {
		return Snapshot{}, err
	}
	if aborted {
		game.Abort()
	}
	return game.Snapshot(), nil
}

func replayGame(seed uint64, sessionIDs [2]string, creatureIDs [2]string, commands []Command, finalTick uint64) (*Game, error) {
	if finalTick > MaxTicks {
		return nil, errors.New("replay tick exceeds match limit")
	}
	game, err := NewGame(seed, sessionIDs, creatureIDs)
	if err != nil {
		return nil, err
	}
	ordered := append([]Command(nil), commands...)
	sort.SliceStable(ordered, func(i, j int) bool {
		if ordered[i].Tick != ordered[j].Tick {
			return ordered[i].Tick < ordered[j].Tick
		}
		return ordered[i].Slot < ordered[j].Slot
	})
	position := 0
	for game.tick < finalTick {
		targetTick := game.tick + 1
		for position < len(ordered) && ordered[position].Tick == targetTick {
			command := ordered[position]
			if command.Slot < 0 || command.Slot > 1 {
				return nil, errors.New("replay slot is invalid")
			}
			if err := game.QueueInput(sessionIDs[command.Slot], Input{InputID: command.InputID, Action: command.Action}); err != nil {
				return nil, err
			}
			position++
		}
		if position < len(ordered) && ordered[position].Tick < targetTick {
			return nil, errors.New("replay command tick is invalid")
		}
		game.Step()
		if game.status != "running" && game.tick < finalTick {
			return nil, errors.New("replay continues after terminal state")
		}
	}
	if position != len(ordered) {
		return nil, errors.New("replay contains commands after final tick")
	}
	return game, nil
}

func (g *Game) result() *Result {
	if g.status == "running" {
		return nil
	}
	winner := -1
	if g.status == "slot_0_wins" {
		winner = 0
	} else if g.status == "slot_1_wins" {
		winner = 1
	} else if g.status == "timeout" {
		if g.fighters[0].HP > g.fighters[1].HP {
			winner = 0
		} else if g.fighters[1].HP > g.fighters[0].HP {
			winner = 1
		}
	}
	return &Result{RulesVersion: RulesVersion, Seed: fmt.Sprintf("%016x", g.seed), Tick: g.tick, Outcome: g.status, WinnerSlot: winner, StateHash: g.StateHash()}
}

func movementPerTick(speed int32) int32 { return speed * FixedScale / TickRate }

func validAction(action string) bool {
	switch action {
	case "north", "south", "east", "west", "light", "heavy", "special", "guard", "dash", "wait":
		return true
	default:
		return false
	}
}

func clamp(value, minimum, maximum int32) int32 {
	if value < minimum {
		return minimum
	}
	if value > maximum {
		return maximum
	}
	return value
}

func abs32(value int32) int32 {
	if value < 0 {
		return -value
	}
	return value
}

func sign32(value int32) int32 {
	if value < 0 {
		return -1
	}
	if value > 0 {
		return 1
	}
	return 0
}
