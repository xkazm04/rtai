class_name RingsideClient
extends RefCounted
## The socket half of the Ringside link: Godot's WebSocketPeer to ws://127.0.0.1:<port>, polled
## by its owner once a frame, never blocking. While the bridge is absent it retries with a
## doubling backoff (backoff_ms from the table) and logs one line per outage, not per try. Times
## are wall-clock milliseconds passed in by the caller (the backoff only: never the sim).
## `opened` fires on each (re)connect: the owner sends `hello` first, as the protocol requires.

signal opened
signal received(envelope: Dictionary)

## A connect still not open after this long is given up and retried (a silent port).
const CONNECT_TIMEOUT_MS: int = 4000

var url: String = ""
var min_ms: int = 1000
var max_ms: int = 30000
var peer: WebSocketPeer = null
var delay_ms: int = 0
var next_try_ms: int = 0
var _connect_started_ms: int = 0
var _was_open: bool = false
var _logged_outage: bool = false


func _init(p_url: String, p_min_ms: int = 1000, p_max_ms: int = 30000) -> void:
	url = p_url
	min_ms = p_min_ms
	max_ms = p_max_ms
	delay_ms = p_min_ms


func is_open() -> bool:
	return peer != null and peer.get_ready_state() == WebSocketPeer.STATE_OPEN


## One poll at wall time `now_ms`: connect when due, read every waiting frame.
func poll(now_ms: int) -> void:
	if peer == null:
		if now_ms >= next_try_ms:
			_connect(now_ms)
		return
	peer.poll()
	match peer.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			if not _was_open:
				_was_open = true
				_logged_outage = false
				delay_ms = min_ms
				Log.info("ringside", "connected to %s" % url)
				opened.emit()
			_drain()
		WebSocketPeer.STATE_CLOSED:
			_closed(now_ms)
		WebSocketPeer.STATE_CONNECTING:
			if now_ms - _connect_started_ms > CONNECT_TIMEOUT_MS:
				peer.close()
				_closed(now_ms)


## Sends one envelope of `type` (dropped, false, while not connected).
func send(type: String, body: Dictionary) -> bool:
	if not is_open():
		return false
	return peer.send_text(RingsideEnvelope.encode(type, body)) == OK


func close() -> void:
	if peer != null:
		peer.close()
	peer = null
	_was_open = false


func _connect(now_ms: int) -> void:
	_connect_started_ms = now_ms
	peer = WebSocketPeer.new()
	if peer.connect_to_url(url) != OK:
		_closed(now_ms)


func _drain() -> void:
	while peer != null and peer.get_available_packet_count() > 0:
		var text: String = peer.get_packet().get_string_from_utf8()
		var envelope: Dictionary = RingsideEnvelope.decode(text)
		if not envelope.is_empty():
			received.emit(envelope)


func _closed(now_ms: int) -> void:
	if not _logged_outage:
		_logged_outage = true
		var why: String = "lost" if _was_open else "not reachable"
		Log.info("ringside", "bridge %s at %s: retrying in the background" % [why, url])
	peer = null
	_was_open = false
	next_try_ms = now_ms + delay_ms
	delay_ms = mini(delay_ms * 2, max_ms)
