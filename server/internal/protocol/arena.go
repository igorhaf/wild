package protocol

import (
	"bytes"
	"encoding/json"
	"errors"
	"io"
)

type ArenaInput struct {
	InputID uint32 `json:"input_id"`
	Action  string `json:"action"`
}

func DecodeArenaInput(payload []byte) (ArenaInput, error) {
	var input ArenaInput
	decoder := json.NewDecoder(bytes.NewReader(payload))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&input); err != nil {
		return ArenaInput{}, err
	}
	if err := requireJSONEOF(decoder); err != nil {
		return ArenaInput{}, err
	}
	if input.InputID == 0 || !validArenaAction(input.Action) {
		return ArenaInput{}, errors.New("arena input has an invalid sequence or action")
	}
	return input, nil
}

func ValidateArenaStart(payload []byte) error {
	return validateEmptyObject(payload, "arena start request")
}

func ValidateTeamArenaStart(payload []byte) error {
	return validateEmptyObject(payload, "team arena start request")
}

func DecodeTeamArenaInput(payload []byte) (ArenaInput, error) {
	return DecodeArenaInput(payload)
}

func validateEmptyObject(payload []byte, label string) error {
	var value map[string]json.RawMessage
	decoder := json.NewDecoder(bytes.NewReader(payload))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&value); err != nil {
		return err
	}
	if err := requireJSONEOF(decoder); err != nil {
		return err
	}
	if value == nil || len(value) != 0 {
		return errors.New(label + " must be an empty object")
	}
	return nil
}

func requireJSONEOF(decoder *json.Decoder) error {
	var extra any
	if err := decoder.Decode(&extra); !errors.Is(err, io.EOF) {
		if err == nil {
			return errors.New("multiple JSON values are not accepted")
		}
		return err
	}
	return nil
}

func validArenaAction(action string) bool {
	switch action {
	case "north", "south", "east", "west", "light", "heavy", "special", "guard", "dash", "wait":
		return true
	default:
		return false
	}
}
