package cooperative

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
)

const (
	RulesVersion = "coop-seed-grove-v1"
	TickRate     = 60
	GridSize     = 8
	SeedCount    = 4
	MaxTicks     = 60 * 90
)

var ErrInvalidInput = errors.New("invalid cooperative input")

type Coord struct {
	X int `json:"x"`
	Y int `json:"y"`
}

type Collectible struct {
	ID int `json:"id"`
	X  int `json:"x"`
	Y  int `json:"y"`
}

type Player struct {
	Slot       int    `json:"slot"`
	X          int    `json:"x"`
	Y          int    `json:"y"`
	Collected  int    `json:"collected"`
	InputCount uint32 `json:"input_count"`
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
	RulesVersion string        `json:"rules_version"`
	Seed         string        `json:"seed"`
	Tick         uint64        `json:"tick"`
	Status       string        `json:"status"`
	Players      [2]Player     `json:"players"`
	Seeds        []Collectible `json:"seeds"`
	InputIDs     [2]uint32     `json:"input_ids"`
	StateHash    string        `json:"state_hash"`
}

type Result struct {
	RulesVersion string `json:"rules_version"`
	Seed         string `json:"seed"`
	Tick         uint64 `json:"tick"`
	Outcome      string `json:"outcome"`
	StateHash    string `json:"state_hash"`
}

type Game struct {
	seed      uint64
	tick      uint64
	status    string
	players   [2]Player
	playerIDs [2]string
	seeds     []Collectible
	nextInput [2]uint32
	pending   [2]*Input
	commands  []Command
}

func NewGame(seed uint64, playerIDs [2]string) (*Game, error) {
	if playerIDs[0] == "" || playerIDs[1] == "" || playerIDs[0] == playerIDs[1] {
		return nil, errors.New("game requires two distinct sessions")
	}
	if seed == 0 {
		seed = 0x9e3779b97f4a7c15
	}
	g := &Game{
		seed:      seed,
		status:    "running",
		playerIDs: playerIDs,
		players: [2]Player{
			{Slot: 0, X: 0, Y: 0},
			{Slot: 1, X: GridSize - 1, Y: GridSize - 1},
		},
	}
	g.seeds = generateSeeds(seed, g.players)
	return g, nil
}

func (g *Game) QueueInput(sessionID string, input Input) error {
	if g.status != "running" || input.InputID == 0 || !validAction(input.Action) {
		return ErrInvalidInput
	}
	slot := -1
	for index, id := range g.playerIDs {
		if id == sessionID {
			slot = index
			break
		}
	}
	if slot < 0 || input.InputID != g.nextInput[slot]+1 || g.pending[slot] != nil {
		return ErrInvalidInput
	}
	g.nextInput[slot] = input.InputID
	copy := input
	g.pending[slot] = &copy
	return nil
}

// RebindSession reconnects a player to the same slot without resetting the
// authoritative state or the slot's accepted input sequence.
func (g *Game) RebindSession(oldID, newID string) error {
	if g.status != "running" || oldID == "" || newID == "" || oldID == newID {
		return errors.New("invalid cooperative session rebind")
	}
	oldSlot := -1
	for slot, id := range g.playerIDs {
		if id == newID {
			return errors.New("new cooperative session is already bound")
		}
		if id == oldID {
			oldSlot = slot
		}
	}
	if oldSlot < 0 {
		return errors.New("old cooperative session is not bound")
	}
	g.playerIDs[oldSlot] = newID
	return nil
}

// Step advances exactly one authoritative 1/60-second simulation tick.
func (g *Game) Step() (Snapshot, *Result) {
	if g.status != "running" {
		return g.Snapshot(), g.result()
	}
	g.tick++
	for slot := range g.players {
		input := g.pending[slot]
		g.pending[slot] = nil
		if input == nil {
			continue
		}
		player := &g.players[slot]
		applyAction(player, input.Action)
		player.InputCount = input.InputID
		g.commands = append(g.commands, Command{Tick: g.tick, Slot: slot, InputID: input.InputID, Action: input.Action})
		g.collect(slot)
	}
	if len(g.seeds) == 0 && g.players[0].InputCount > 0 && g.players[1].InputCount > 0 {
		g.status = "success"
	} else if g.tick >= MaxTicks {
		g.status = "timeout"
	}
	snapshot := g.Snapshot()
	return snapshot, g.result()
}

func (g *Game) Snapshot() Snapshot {
	seed := fmt.Sprintf("%016x", g.seed)
	seeds := make([]Collectible, len(g.seeds))
	copy(seeds, g.seeds)
	snapshot := Snapshot{
		RulesVersion: RulesVersion,
		Seed:         seed,
		Tick:         g.tick,
		Status:       g.status,
		Players:      g.players,
		Seeds:        seeds,
		InputIDs:     g.nextInput,
	}
	snapshot.StateHash = g.StateHash()
	return snapshot
}

func (g *Game) Result() *Result { return g.result() }

func (g *Game) Status() string { return g.status }

func (g *Game) Abort() {
	if g.status == "running" {
		g.status = "aborted"
		g.pending = [2]*Input{}
	}
}

func (g *Game) Commands() []Command { return append([]Command(nil), g.commands...) }

func (g *Game) StateHash() string {
	state := struct {
		RulesVersion string        `json:"rules_version"`
		Seed         uint64        `json:"seed"`
		Tick         uint64        `json:"tick"`
		Status       string        `json:"status"`
		Players      [2]Player     `json:"players"`
		Seeds        []Collectible `json:"seeds"`
	}{RulesVersion, g.seed, g.tick, g.status, g.players, g.seeds}
	data, _ := json.Marshal(state)
	digest := sha256.Sum256(data)
	return hex.EncodeToString(digest[:])
}

func Replay(seed uint64, playerIDs [2]string, commands []Command) (Snapshot, error) {
	g, err := NewGame(seed, playerIDs)
	if err != nil {
		return Snapshot{}, err
	}
	ordered := append([]Command(nil), commands...)
	for i := 1; i < len(ordered); i++ {
		for j := i; j > 0 && (ordered[j].Tick < ordered[j-1].Tick || (ordered[j].Tick == ordered[j-1].Tick && ordered[j].Slot < ordered[j-1].Slot)); j-- {
			ordered[j], ordered[j-1] = ordered[j-1], ordered[j]
		}
	}
	position := 0
	for position < len(ordered) {
		if ordered[position].Tick <= g.tick || ordered[position].Tick > MaxTicks {
			return Snapshot{}, errors.New("replay tick is invalid")
		}
		targetTick := ordered[position].Tick
		for g.tick+1 < targetTick {
			g.Step()
		}
		for position < len(ordered) && ordered[position].Tick == targetTick {
			command := ordered[position]
			if command.Slot < 0 || command.Slot >= len(g.playerIDs) {
				return Snapshot{}, errors.New("replay slot is invalid")
			}
			if err := g.QueueInput(g.playerIDs[command.Slot], Input{InputID: command.InputID, Action: command.Action}); err != nil {
				return Snapshot{}, err
			}
			position++
		}
		g.Step()
	}
	return g.Snapshot(), nil
}

func (g *Game) collect(slot int) {
	player := &g.players[slot]
	remaining := g.seeds[:0]
	for _, seed := range g.seeds {
		if player.X == seed.X && player.Y == seed.Y {
			player.Collected++
			continue
		}
		remaining = append(remaining, seed)
	}
	g.seeds = remaining
}

func (g *Game) result() *Result {
	if g.status == "running" {
		return nil
	}
	return &Result{RulesVersion: RulesVersion, Seed: fmt.Sprintf("%016x", g.seed), Tick: g.tick, Outcome: g.status, StateHash: g.StateHash()}
}

func generateSeeds(seed uint64, players [2]Player) []Collectible {
	rng := seed
	seeds := make([]Collectible, 0, SeedCount)
	for len(seeds) < SeedCount {
		x := int(nextRandom(&rng) % GridSize)
		y := int(nextRandom(&rng) % GridSize)
		if (x == players[0].X && y == players[0].Y) || (x == players[1].X && y == players[1].Y) {
			continue
		}
		duplicate := false
		for _, existing := range seeds {
			if existing.X == x && existing.Y == y {
				duplicate = true
				break
			}
		}
		if !duplicate {
			seeds = append(seeds, Collectible{ID: len(seeds), X: x, Y: y})
		}
	}
	return seeds
}

func nextRandom(state *uint64) uint64 {
	x := *state
	if x == 0 {
		x = 0x9e3779b97f4a7c15
	}
	x ^= x << 13
	x ^= x >> 7
	x ^= x << 17
	*state = x
	return x
}

func validAction(action string) bool {
	switch action {
	case "north", "south", "west", "east", "wait":
		return true
	}
	return false
}

func applyAction(player *Player, action string) {
	switch action {
	case "north":
		if player.Y > 0 {
			player.Y--
		}
	case "south":
		if player.Y < GridSize-1 {
			player.Y++
		}
	case "west":
		if player.X > 0 {
			player.X--
		}
	case "east":
		if player.X < GridSize-1 {
			player.X++
		}
	}
}
