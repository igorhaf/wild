// Package protocol defines the bounded Anima Wilds v1 binary frame contract.
package protocol

import (
	"encoding/binary"
	"errors"
)

const (
	Version        = byte(1)
	HeaderSize     = 10
	MaxPayload     = 1024
	MinMessageKind = byte(1)
	MaxMessageKind = byte(7)
)

var (
	ErrMalformed       = errors.New("malformed frame")
	ErrUnsupportedVer  = errors.New("unsupported protocol version")
	ErrInvalidKind     = errors.New("invalid message kind")
	ErrInvalidSequence = errors.New("invalid sequence")
	ErrPayloadTooLarge = errors.New("payload too large")
)

// Frame carries opaque payload bytes. Message-specific schemas are layered above it.
type Frame struct {
	Version  byte
	Kind     byte
	Sequence uint32
	Payload  []byte
}

func (f Frame) MarshalBinary() ([]byte, error) {
	if f.Version != Version {
		return nil, ErrUnsupportedVer
	}
	if f.Kind < MinMessageKind || f.Kind > MaxMessageKind {
		return nil, ErrInvalidKind
	}
	if f.Sequence == 0 {
		return nil, ErrInvalidSequence
	}
	if len(f.Payload) > MaxPayload {
		return nil, ErrPayloadTooLarge
	}
	out := make([]byte, HeaderSize+len(f.Payload))
	out[0], out[1], out[2], out[3] = 'A', 'W', f.Version, f.Kind
	binary.BigEndian.PutUint32(out[4:8], f.Sequence)
	binary.BigEndian.PutUint16(out[8:10], uint16(len(f.Payload)))
	copy(out[HeaderSize:], f.Payload)
	return out, nil
}

func Parse(data []byte) (Frame, error) {
	if len(data) < HeaderSize || data[0] != 'A' || data[1] != 'W' {
		return Frame{}, ErrMalformed
	}
	if data[2] != Version {
		return Frame{}, ErrUnsupportedVer
	}
	if data[3] < MinMessageKind || data[3] > MaxMessageKind {
		return Frame{}, ErrInvalidKind
	}
	sequence := binary.BigEndian.Uint32(data[4:8])
	if sequence == 0 {
		return Frame{}, ErrInvalidSequence
	}
	payloadLen := int(binary.BigEndian.Uint16(data[8:10]))
	if payloadLen > MaxPayload {
		return Frame{}, ErrPayloadTooLarge
	}
	if len(data) != HeaderSize+payloadLen {
		return Frame{}, ErrMalformed
	}
	payload := append([]byte(nil), data[HeaderSize:]...)
	return Frame{Version: data[2], Kind: data[3], Sequence: sequence, Payload: payload}, nil
}
