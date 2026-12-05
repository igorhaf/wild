package protocol

import "testing"

func TestDecodeArenaInputIsStrictAndBoundedByActionSet(t *testing.T) {
	input, err := DecodeArenaInput([]byte(`{"input_id":1,"action":"light"}`))
	if err != nil || input.InputID != 1 || input.Action != "light" {
		t.Fatalf("valid arena input rejected: %+v %v", input, err)
	}
	for _, payload := range [][]byte{
		[]byte(`{"input_id":0,"action":"light"}`),
		[]byte(`{"input_id":1,"action":"teleport"}`),
		[]byte(`{"input_id":1,"action":"light","damage":9999}`),
		[]byte(`{"input_id":1,"action":"light"}{}`),
		[]byte(`null`),
	} {
		if _, err := DecodeArenaInput(payload); err == nil {
			t.Errorf("invalid arena input accepted: %s", payload)
		}
	}
}

func TestTeamArenaInputAndStartReuseStrictArenaActions(t *testing.T) {
	if err := ValidateTeamArenaStart([]byte(`{}`)); err != nil {
		t.Fatal(err)
	}
	if err := ValidateTeamArenaStart([]byte(`{"slot":0}`)); err == nil {
		t.Fatal("team start accepted client-authored slot")
	}
	input, err := DecodeTeamArenaInput([]byte(`{"input_id":2,"action":"dash"}`))
	if err != nil || input.InputID != 2 || input.Action != "dash" {
		t.Fatalf("team input decode failed: %+v %v", input, err)
	}
	if _, err := DecodeTeamArenaInput([]byte(`{"input_id":2,"action":"dash","damage":900}`)); err == nil {
		t.Fatal("team input accepted an unknown combat field")
	}
}

func TestArenaStartRequiresEmptyObject(t *testing.T) {
	if err := ValidateArenaStart([]byte(`{}`)); err != nil {
		t.Fatalf("empty start request rejected: %v", err)
	}
	for _, payload := range [][]byte{[]byte(`null`), []byte(`{"seed":42}`), []byte(`{} {}`)} {
		if err := ValidateArenaStart(payload); err == nil {
			t.Errorf("invalid arena start accepted: %s", payload)
		}
	}
}
