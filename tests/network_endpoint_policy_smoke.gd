extends SceneTree

const NetworkClientScript = preload("res://scripts/network_client.gd")


func _initialize() -> void:
	assert(NetworkClientScript.supports_server_url("ws://127.0.0.1:9000/ws"), "explicit loopback ws endpoint remains supported")
	assert(NetworkClientScript.supports_server_url("ws://localhost:9000/ws"), "localhost ws endpoint remains supported")
	assert(NetworkClientScript.supports_server_url("wss://community.example/ws"), "remote TLS endpoint is supported")
	assert(NetworkClientScript.supports_server_url("wss://[2001:db8::1]:443/ws"), "bracketed IPv6 TLS endpoint is supported")
	assert(not NetworkClientScript.supports_server_url("ws://community.example/ws"), "remote plaintext WebSocket is rejected")
	assert(not NetworkClientScript.supports_server_url("http://community.example/ws"), "HTTP endpoint is rejected")
	assert(not NetworkClientScript.supports_server_url("wss://user@community.example/ws"), "credentials in URLs are rejected")
	assert(not NetworkClientScript.supports_server_url("wss://community.example /ws"), "whitespace in URLs is rejected")
	assert(not NetworkClientScript.supports_server_url("wss:///ws"), "missing authority is rejected")
	print("network_endpoint_policy_smoke: PASS (loopback ws and remote wss accepted; plaintext remote and malformed endpoints rejected)")
	quit(0)
