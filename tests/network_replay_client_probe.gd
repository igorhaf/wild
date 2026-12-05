extends "res://scripts/network_client.gd"

var replay_requests: Array[Dictionary] = []

func _send_json(kind: int, payload: Dictionary, version: int = 1) -> bool:
	replay_requests.append({"kind": kind, "payload": payload.duplicate(true), "version": version})
	return true
