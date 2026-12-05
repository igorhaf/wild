package protocol

import (
	"bytes"
	"encoding/hex"
	"errors"
	"testing"
)

func TestGoldenFrameAndRoundTrip(t *testing.T) {
	want, err := hex.DecodeString("41570102000000010003616263")
	if err != nil {
		t.Fatal(err)
	}
	frame := Frame{Version: Version, Kind: 2, Sequence: 1, Payload: []byte("abc")}
	encoded, err := frame.MarshalBinary()
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(encoded, want) {
		t.Fatalf("golden mismatch: got %x want %x", encoded, want)
	}
	decoded, err := Parse(want)
	if err != nil {
		t.Fatal(err)
	}
	if decoded.Version != frame.Version || decoded.Kind != frame.Kind || decoded.Sequence != frame.Sequence || !bytes.Equal(decoded.Payload, frame.Payload) {
		t.Fatalf("round trip mismatch: %#v", decoded)
	}
}

func TestRejectMalformedUnsupportedOversizedAndInvalidSequence(t *testing.T) {
	valid := []byte{0x41, 0x57, 1, 2, 0, 0, 0, 1, 0, 0}
	cases := []struct {
		name string
		data []byte
		want error
	}{
		{"short", valid[:9], ErrMalformed},
		{"magic", append([]byte{0, 0}, valid[2:]...), ErrMalformed},
		{"trailing", append(append([]byte{}, valid...), 0), ErrMalformed},
		{"unsupported version", append([]byte{0x41, 0x57, 5}, valid[3:]...), ErrUnsupportedVer},
		{"invalid kind", append(append([]byte{}, valid[:3]...), append([]byte{0}, valid[4:]...)...), ErrInvalidKind},
		{"zero sequence", append(append([]byte{}, valid[:4]...), append([]byte{0, 0, 0, 0}, valid[8:]...)...), ErrInvalidSequence},
		{"oversized", append(append([]byte{}, valid[:8]...), 0x04, 0x01), ErrPayloadTooLarge},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, err := Parse(tc.data)
			if !errors.Is(err, tc.want) {
				t.Fatalf("got %v, want %v", err, tc.want)
			}
		})
	}
}

func TestVersionTwoGameFrame(t *testing.T) {
	for _, kind := range []byte{8, 12, 13, 14} {
		frame := Frame{Version: Version2, Kind: kind, Sequence: 1, Payload: []byte("{}")}
		encoded, err := frame.MarshalBinary()
		if err != nil {
			t.Fatal(err)
		}
		decoded, err := Parse(encoded)
		if err != nil {
			t.Fatal(err)
		}
		if decoded.Version != Version2 || decoded.Kind != kind || decoded.Sequence != 1 || !bytes.Equal(decoded.Payload, []byte("{}")) {
			t.Fatalf("version two round trip mismatch: %#v", decoded)
		}
	}
	for _, kind := range []byte{8, 9} {
		if _, err := (Frame{Version: Version, Kind: kind, Sequence: 1}).MarshalBinary(); err != nil {
			t.Fatalf("version one should accept lobby discovery kind %d, got %v", kind, err)
		}
	}
	if _, err := (Frame{Version: Version, Kind: 12, Sequence: 1}).MarshalBinary(); err != nil {
		t.Fatalf("version one should accept matchmaking cancellation kind, got %v", err)
	}
	for _, kind := range []byte{13, 14, 15, 16, 17, 18} {
		if _, err := (Frame{Version: Version, Kind: kind, Sequence: 1}).MarshalBinary(); err != nil {
			t.Fatalf("version one should accept spectator/replay kind %d, got %v", kind, err)
		}
	}
	if _, err := (Frame{Version: Version, Kind: 19, Sequence: 1}).MarshalBinary(); !errors.Is(err, ErrInvalidKind) {
		t.Fatalf("version one must reject kinds outside spectator/replay contract, got %v", err)
	}
}

func TestVersionThreeArenaGoldenAndKindRange(t *testing.T) {
	want, err := hex.DecodeString("4157030e01020304001f7b22696e7075745f6964223a312c22616374696f6e223a226c69676874227d")
	if err != nil {
		t.Fatal(err)
	}
	frame := Frame{Version: Version3, Kind: 14, Sequence: 0x01020304, Payload: []byte(`{"input_id":1,"action":"light"}`)}
	encoded, err := frame.MarshalBinary()
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(encoded, want) {
		t.Fatalf("version 3 arena golden mismatch: got %x want %x", encoded, want)
	}
	decoded, err := Parse(want)
	if err != nil || decoded.Version != Version3 || decoded.Kind != 14 {
		t.Fatalf("version 3 arena vector failed to decode: %#v %v", decoded, err)
	}
	for _, kind := range []byte{MinV3Kind, MaxV3Kind} {
		if _, err := (Frame{Version: Version3, Kind: kind, Sequence: 1, Payload: []byte("{}")}).MarshalBinary(); err != nil {
			t.Fatalf("version 3 kind %d should be valid: %v", kind, err)
		}
	}
	for _, invalid := range []Frame{
		{Version: Version3, Kind: MinV3Kind - 1, Sequence: 1},
		{Version: Version3, Kind: MaxV3Kind + 1, Sequence: 1},
		{Version: Version2, Kind: MaxV2Kind + 1, Sequence: 1},
	} {
		if _, err := invalid.MarshalBinary(); !errors.Is(err, ErrInvalidKind) {
			t.Fatalf("invalid arena frame accepted: %#v, err=%v", invalid, err)
		}
	}
}

func TestVersionFourTeamArenaKindRange(t *testing.T) {
	for _, kind := range []byte{MinV4Kind, MaxV4Kind} {
		encoded, err := (Frame{Version: Version4, Kind: kind, Sequence: 1, Payload: []byte("{}")}).MarshalBinary()
		if err != nil {
			t.Fatalf("version 4 kind %d should be valid: %v", kind, err)
		}
		decoded, err := Parse(encoded)
		if err != nil || decoded.Version != Version4 || decoded.Kind != kind {
			t.Fatalf("version 4 kind %d round trip failed: %#v %v", kind, decoded, err)
		}
	}
	for _, invalid := range []Frame{
		{Version: Version4, Kind: MinV4Kind - 1, Sequence: 1},
		{Version: Version4, Kind: MaxV4Kind + 1, Sequence: 1},
		{Version: Version3, Kind: MinV4Kind, Sequence: 1},
		{Version: Version4, Kind: 19, Sequence: 1},
	} {
		if _, err := invalid.MarshalBinary(); !errors.Is(err, ErrInvalidKind) {
			t.Fatalf("versioned team kind was accepted: %#v err=%v", invalid, err)
		}
	}
}

func TestMarshalRejectsInvalidFields(t *testing.T) {
	cases := []struct {
		name  string
		frame Frame
		want  error
	}{
		{"unsupported version", Frame{Version: 5, Kind: 1, Sequence: 1}, ErrUnsupportedVer},
		{"invalid kind", Frame{Version: 1, Kind: 0, Sequence: 1}, ErrInvalidKind},
		{"invalid sequence", Frame{Version: 1, Kind: 1}, ErrInvalidSequence},
		{"oversized payload", Frame{Version: 1, Kind: 1, Sequence: 1, Payload: bytes.Repeat([]byte{1}, MaxPayload+1)}, ErrPayloadTooLarge},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, err := tc.frame.MarshalBinary()
			if !errors.Is(err, tc.want) {
				t.Fatalf("got %v, want %v", err, tc.want)
			}
		})
	}
}
