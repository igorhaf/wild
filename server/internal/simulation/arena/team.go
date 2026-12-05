package arena

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"sort"
)

// TeamRulesVersion identifies the additive four-slot ruleset. The duel ruleset
// remains unchanged so existing AW v3 matches and replays retain their schema.
const TeamRulesVersion = "arena-team-authority-v1"

const TeamTickLimit = 90 * TickRate

type TeamFighter struct {
	Fighter
	Team int `json:"team"`
}

type TeamSnapshot struct {
	RulesVersion string         `json:"rules_version"`
	Seed         string         `json:"seed"`
	Tick         uint64         `json:"tick"`
	Status       string         `json:"status"`
	Fighters     [4]TeamFighter `json:"fighters"`
	InputIDs     [4]uint32      `json:"input_ids"`
	StateHash    string         `json:"state_hash"`
}

// TeamWireFighter is the bounded presentation projection sent to clients.
// Full cooldown/internal simulation state stays in replay/hash state; keeping
// the wire projection under the 1 KiB frame limit leaves room for four slots.
type TeamWireFighter struct {
	Slot       int    `json:"slot"`
	Team       int    `json:"team"`
	CreatureID string `json:"creature_id"`
	X          int32  `json:"x"`
	Y          int32  `json:"y"`
	HP         int16  `json:"hp"`
	Energy     int32  `json:"energy"`
	Facing     int8   `json:"facing"`
	Guarding   bool   `json:"guarding"`
}

type TeamWireSnapshot struct {
	RulesVersion string             `json:"rules_version"`
	Seed         string             `json:"seed"`
	Tick         uint64             `json:"tick"`
	Status       string             `json:"status"`
	Fighters     [4]TeamWireFighter `json:"fighters"`
	InputIDs     [4]uint32          `json:"input_ids"`
	StateHash    string             `json:"state_hash"`
}

type TeamResult struct {
	RulesVersion string `json:"rules_version"`
	Seed         string `json:"seed"`
	Tick         uint64 `json:"tick"`
	Outcome      string `json:"outcome"`
	WinnerTeam   int    `json:"winner_team"`
	StateHash    string `json:"state_hash"`
}

// TeamGame assigns one authoritative fighter slot to each of four distinct
// sessions. Slots 0-1 are team 0; slots 2-3 are team 1.
type TeamGame struct {
	seed      uint64
	tick      uint64
	status    string
	fighters  [4]TeamFighter
	profiles  [4]profile
	sessions  [4]string
	nextInput [4]uint32
	pending   [4]*Input
	commands  []Command
}

func NewTeamGame(seed uint64, sessionIDs [4]string, creatureIDs [4]string) (*TeamGame, error) {
	seen := make(map[string]struct{}, len(sessionIDs))
	profiles := [4]profile{}
	for slot, sessionID := range sessionIDs {
		if sessionID == "" {
			return nil, errors.New("team arena requires four distinct sessions")
		}
		if _, exists := seen[sessionID]; exists {
			return nil, errors.New("team arena requires four distinct sessions")
		}
		seen[sessionID] = struct{}{}
		value, ok := approvedProfile(creatureIDs[slot])
		if !ok {
			return nil, fmt.Errorf("creature %q is not in the approved arena roster", creatureIDs[slot])
		}
		profiles[slot] = value
	}
	if seed == 0 {
		seed = 0x9e3779b97f4a7c15
	}
	game := &TeamGame{seed: seed, status: "running", profiles: profiles, sessions: sessionIDs}
	positions := [4][2]int32{{140, 220}, {220, 300}, {420, 220}, {500, 300}}
	for slot := range game.fighters {
		team := slot / 2
		facing := int8(1)
		if team == 1 {
			facing = -1
		}
		game.fighters[slot] = TeamFighter{
			Fighter: Fighter{Slot: slot, CreatureID: creatureIDs[slot], X: positions[slot][0] * FixedScale, Y: positions[slot][1] * FixedScale, HP: profiles[slot].maxHP, Energy: profiles[slot].maxEnergy, Facing: facing},
			Team:    team,
		}
	}
	return game, nil
}

func (g *TeamGame) QueueInput(sessionID string, input Input) error {
	if g.status != "running" || input.InputID == 0 || !validAction(input.Action) {
		return ErrInvalidInput
	}
	slot := -1
	for index, id := range g.sessions {
		if id == sessionID {
			slot = index
			break
		}
	}
	if slot < 0 || g.fighters[slot].HP == 0 || input.InputID != g.nextInput[slot]+1 || g.pending[slot] != nil {
		return ErrInvalidInput
	}
	copy := input
	g.pending[slot] = &copy
	g.nextInput[slot] = input.InputID
	return nil
}

func (g *TeamGame) Step() (TeamSnapshot, *TeamResult) {
	if g.status != "running" {
		return g.Snapshot(), g.result()
	}
	g.tick++
	var actions [4]string
	for slot := range g.fighters {
		fighter := &g.fighters[slot].Fighter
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
	for slot, action := range actions {
		fighter := &g.fighters[slot].Fighter
		if fighter.HP == 0 {
			continue
		}
		switch action {
		case "guard":
			fighter.Guarding = true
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
			if fighter.DashCooldown == 0 {
				fighter.DashTicks = 14
				fighter.DashCooldown = 48
				fighter.Invulnerability = 13
				fighter.X += int32(fighter.Facing) * 16 * FixedScale
			}
		}
		fighter.X = clamp(fighter.X, ArenaLeft, ArenaRight)
		fighter.Y = clamp(fighter.Y, ArenaTop, ArenaBottom)
	}
	for slot := range g.fighters {
		if g.fighters[slot].HP == 0 {
			continue
		}
		target := g.nearestOpponent(slot)
		if target >= 0 {
			if g.fighters[slot].X < g.fighters[target].X {
				g.fighters[slot].Facing = 1
			} else if g.fighters[slot].X > g.fighters[target].X {
				g.fighters[slot].Facing = -1
			}
		}
	}
	var damage [4]int16
	for slot, action := range actions {
		attacker := &g.fighters[slot].Fighter
		targetSlot := g.nearestOpponent(slot)
		if attacker.HP == 0 || targetSlot < 0 || attacker.AttackCooldown > 0 {
			continue
		}
		target := &g.fighters[targetSlot].Fighter
		p := g.profiles[slot]
		var amount int16
		switch action {
		case "light":
			amount = p.baseDamage
			attacker.AttackCooldown = 24
		case "heavy":
			amount = p.baseDamage * 3 / 2
			attacker.AttackCooldown = 38
		case "special":
			if attacker.Energy < SpecialCost || attacker.SpecialCooldown > 0 {
				continue
			}
			attacker.Energy -= SpecialCost
			attacker.SpecialCooldown = 72
			amount = p.special
		default:
			continue
		}
		if abs32(attacker.X-target.X) > p.reach*FixedScale || abs32(attacker.Y-target.Y) > 42*FixedScale || int8(sign32(target.X-attacker.X)) != attacker.Facing || target.Invulnerability > 0 {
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
		fighter := &g.fighters[slot].Fighter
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
	team0Alive, team1Alive := g.teamAlive(0), g.teamAlive(1)
	if !team0Alive && !team1Alive {
		g.status = "draw"
	} else if !team0Alive {
		g.status = "team_1_wins"
	} else if !team1Alive {
		g.status = "team_0_wins"
	} else if g.tick >= TeamTickLimit {
		g.status = "timeout"
	}
	return g.Snapshot(), g.result()
}

func (g *TeamGame) nearestOpponent(slot int) int {
	best, bestDistance := -1, int64(^uint64(0)>>1)
	for other := range g.fighters {
		if g.fighters[other].Team == g.fighters[slot].Team || g.fighters[other].HP == 0 {
			continue
		}
		dx := int64(g.fighters[slot].X - g.fighters[other].X)
		if dx < 0 {
			dx = -dx
		}
		dy := int64(g.fighters[slot].Y - g.fighters[other].Y)
		if dy < 0 {
			dy = -dy
		}
		distance := dx + dy
		if distance < bestDistance {
			best, bestDistance = other, distance
		}
	}
	return best
}

func (g *TeamGame) teamAlive(team int) bool {
	for _, fighter := range g.fighters {
		if fighter.Team == team && fighter.HP > 0 {
			return true
		}
	}
	return false
}

func (g *TeamGame) Snapshot() TeamSnapshot {
	snapshot := TeamSnapshot{RulesVersion: TeamRulesVersion, Seed: fmt.Sprintf("%016x", g.seed), Tick: g.tick, Status: g.status, Fighters: g.fighters, InputIDs: g.nextInput}
	snapshot.StateHash = g.StateHash()
	return snapshot
}

func (snapshot TeamSnapshot) Wire() TeamWireSnapshot {
	wire := TeamWireSnapshot{RulesVersion: snapshot.RulesVersion, Seed: snapshot.Seed, Tick: snapshot.Tick, Status: snapshot.Status, InputIDs: snapshot.InputIDs, StateHash: snapshot.StateHash}
	for slot, fighter := range snapshot.Fighters {
		wire.Fighters[slot] = TeamWireFighter{Slot: fighter.Slot, Team: fighter.Team, CreatureID: fighter.CreatureID, X: fighter.X, Y: fighter.Y, HP: fighter.HP, Energy: fighter.Energy, Facing: fighter.Facing, Guarding: fighter.Guarding}
	}
	return wire
}

func (g *TeamGame) StateHash() string {
	state := struct {
		RulesVersion string         `json:"rules_version"`
		Seed         uint64         `json:"seed"`
		Tick         uint64         `json:"tick"`
		Status       string         `json:"status"`
		Fighters     [4]TeamFighter `json:"fighters"`
		InputIDs     [4]uint32      `json:"input_ids"`
	}{TeamRulesVersion, g.seed, g.tick, g.status, g.fighters, g.nextInput}
	encoded, _ := json.Marshal(state)
	digest := sha256.Sum256(encoded)
	return hex.EncodeToString(digest[:])
}

func (g *TeamGame) Commands() []Command { return append([]Command(nil), g.commands...) }
func (g *TeamGame) Status() string      { return g.status }
func (g *TeamGame) Result() *TeamResult { return g.result() }

func (g *TeamGame) RebindSession(previousID, nextID string) error {
	if g.status != "running" || previousID == "" || nextID == "" || previousID == nextID {
		return errors.New("team arena session cannot be rebound")
	}
	for _, id := range g.sessions {
		if id == nextID {
			return errors.New("new team arena session already owns a fighter slot")
		}
	}
	for slot, id := range g.sessions {
		if id == previousID {
			g.sessions[slot] = nextID
			return nil
		}
	}
	return errors.New("previous team arena session does not own a fighter slot")
}

func (g *TeamGame) Abort() {
	if g.status == "running" {
		g.status = "aborted"
		g.pending = [4]*Input{}
	}
}

func (g *TeamGame) result() *TeamResult {
	if g.status == "running" {
		return nil
	}
	winner := -1
	if g.status == "team_0_wins" {
		winner = 0
	} else if g.status == "team_1_wins" {
		winner = 1
	} else if g.status == "timeout" {
		hp := [2]int16{}
		for _, fighter := range g.fighters {
			hp[fighter.Team] += fighter.HP
		}
		if hp[0] > hp[1] {
			winner = 0
		} else if hp[1] > hp[0] {
			winner = 1
		}
	}
	return &TeamResult{RulesVersion: TeamRulesVersion, Seed: fmt.Sprintf("%016x", g.seed), Tick: g.tick, Outcome: g.status, WinnerTeam: winner, StateHash: g.StateHash()}
}

func (g *TeamGame) ReplayData() (uint64, [4]string, []Command) {
	creatures := [4]string{}
	for i := range creatures {
		creatures[i] = g.fighters[i].CreatureID
	}
	return g.seed, creatures, g.Commands()
}

func TeamReplay(seed uint64, sessions [4]string, creatures [4]string, commands []Command, finalTick uint64) (TeamSnapshot, error) {
	return TeamReplayWithAbort(seed, sessions, creatures, commands, finalTick, false)
}

func TeamReplayWithAbort(seed uint64, sessions [4]string, creatures [4]string, commands []Command, finalTick uint64, aborted bool) (TeamSnapshot, error) {
	if finalTick > TeamTickLimit {
		return TeamSnapshot{}, errors.New("team replay tick exceeds match limit")
	}
	g, err := NewTeamGame(seed, sessions, creatures)
	if err != nil {
		return TeamSnapshot{}, err
	}
	ordered := append([]Command(nil), commands...)
	sort.SliceStable(ordered, func(i, j int) bool {
		if ordered[i].Tick != ordered[j].Tick {
			return ordered[i].Tick < ordered[j].Tick
		}
		return ordered[i].Slot < ordered[j].Slot
	})
	position := 0
	for g.tick < finalTick {
		targetTick := g.tick + 1
		for position < len(ordered) && ordered[position].Tick == targetTick {
			command := ordered[position]
			if command.Slot < 0 || command.Slot >= 4 {
				return TeamSnapshot{}, errors.New("team replay slot is invalid")
			}
			if err := g.QueueInput(sessions[command.Slot], Input{InputID: command.InputID, Action: command.Action}); err != nil {
				return TeamSnapshot{}, err
			}
			position++
		}
		if position < len(ordered) && ordered[position].Tick < targetTick {
			return TeamSnapshot{}, errors.New("team replay command tick is invalid")
		}
		g.Step()
		if g.status != "running" && g.tick < finalTick {
			return TeamSnapshot{}, errors.New("team replay continues after terminal state")
		}
	}
	if position != len(ordered) {
		return TeamSnapshot{}, errors.New("team replay contains commands after final tick")
	}
	if aborted {
		g.Abort()
	}
	return g.Snapshot(), nil
}
