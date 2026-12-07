extends GutTest
## RingsideClient (features/ringside) against a real local WebSocket server (TCPServer +
## WebSocketPeer in GDScript): the first frame it sends is the hello its owner writes on
## `opened`, a bridge frame arrives decoded, and an absent bridge only schedules a retry.

const DEADLINE_MS: int = RingsideClient.CONNECT_TIMEOUT_MS + 2000

var server: TCPServer
var bridge: WebSocketPeer = null
var got: Array[Dictionary] = []


func before_each() -> void:
	server = TCPServer.new()
	assert_eq(server.listen(0, "127.0.0.1"), OK)
	bridge = null
	got.clear()


func after_each() -> void:
	if bridge != null:
		bridge.close()
	server.stop()


## Polls both ends until `done` says so or the deadline passes; false on the deadline.
func _pump(client: RingsideClient, done: Callable) -> bool:
	var until: int = Time.get_ticks_msec() + DEADLINE_MS
	while Time.get_ticks_msec() < until:
		client.poll(Time.get_ticks_msec())
		if bridge == null and server.is_connection_available():
			bridge = WebSocketPeer.new()
			assert_eq(bridge.accept_stream(server.take_connection()), OK)
		if bridge != null:
			bridge.poll()
		if done.call():
			return true
		OS.delay_msec(5)
	return false


func _bridge_text() -> String:
	if bridge == null or bridge.get_available_packet_count() == 0:
		return ""
	return bridge.get_packet().get_string_from_utf8()


func test_hello_is_the_first_frame_and_bridge_frames_arrive_decoded() -> void:
	var url: String = "ws://127.0.0.1:%d" % server.get_local_port()
	var client: RingsideClient = RingsideClient.new(url, 100, 1000)
	var hello: Dictionary = {"game_id": "gtai", "protocol": 1, "verbs": [], "limits": {}}
	@warning_ignore("return_value_discarded")
	client.opened.connect(func() -> void: client.send("hello", hello))
	@warning_ignore("return_value_discarded")
	client.received.connect(func(e: Dictionary) -> void: got.append(e))
	var first: Array[String] = [""]
	var heard: Callable = func() -> bool:
		first[0] = _bridge_text() if first[0] == "" else first[0]
		return first[0] != ""
	assert_true(_pump(client, heard), "the bridge got a frame")
	var env: Dictionary = RingsideEnvelope.decode(first[0], RingsideEnvelope.OUTGOING)
	assert_eq(str(env.get("type", "")), "hello")
	var body: Dictionary = env.get("body", {})
	assert_eq(str(body.get("game_id", "")), "gtai")
	var welcome: String = RingsideEnvelope.encode("welcome", {"protocol": 1, "pending": 0})
	assert_eq(bridge.send_text(welcome), OK)
	assert_true(_pump(client, func() -> bool: return not got.is_empty()), "the game got it")
	assert_eq(str(got[0].get("type", "")), "welcome")
	client.close()


func test_an_absent_bridge_only_schedules_a_doubling_retry() -> void:
	var port: int = server.get_local_port()
	server.stop()
	var client: RingsideClient = RingsideClient.new("ws://127.0.0.1:%d" % port, 100, 1000)
	var closed: Callable = func() -> bool: return client.peer == null and client.next_try_ms > 0
	assert_true(_pump(client, closed), "the refused connect was noticed")
	assert_false(client.is_open())
	assert_eq(client.delay_ms, 200, "the next wait doubles")
	assert_false(client.send("ack", {"ids": []}), "nothing is sent while down")
