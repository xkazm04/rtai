class_name FieldSession
extends RefCounted
## One attempt. The caller owns the scene and all campaign decisions. Every tick,
## including accelerated reviews, crosses this boundary exactly once.
signal settled(receipt: Dictionary)

const SCHEMA: String = "gtai.field_result/1"
const FINAL: Array[StringName] = [&"win", &"loss"]
var id: String
var game: Node
var ticks: int = 0
var outcome: StringName
var _receipt: Dictionary = {}
var _advancing: bool = false


## Only trusted in-process callers supply a context. It never names a scene.
## Refuse an unsupported scenario rather than silently dropping the request.
func begin(job: String, adapter: Node, pilot: bool, context: Dictionary = {}) -> bool:
	if not id.is_empty() or job.is_empty() or not is_instance_valid(adapter):
		return false
	if not accepts(adapter):
		return false
	var initial: StringName = adapter.get(&"outcome")
	if not initial.is_empty():
		return false
	if not context.is_empty():
		if not adapter.has_method(&"configure"):
			return false
		var ok: bool = adapter.call(&"configure", context.duplicate(true))
		if not ok:
			return false
	id = job
	game = adapter
	if game.has_method(&"set_pilot"):
		game.call(&"set_pilot", pilot)
	return true


static func accepts(adapter: Node) -> bool:
	if not is_instance_valid(adapter) or &"outcome" not in adapter:
		return false
	var script: Script = adapter.get_script()
	return accepts_script(script)


static func accepts_script(script: Script) -> bool:
	if not script or not script.can_instantiate():
		return false
	var found: int = 0
	for property: Dictionary in script.get_script_property_list():
		if property["name"] == "outcome" and property["type"] == TYPE_STRING_NAME:
			found |= 4
	for method: Dictionary in script.get_script_method_list():
		var args: Array = method["args"]
		var method_name: String = method["name"]
		match method_name:
			"advance":
				if args.size() != 1 or args[0]["type"] != TYPE_BOOL:
					return false
				found |= 1
			"report":
				if not args.is_empty() or method["return"]["type"] != TYPE_DICTIONARY:
					return false
				found |= 2
			"set_pilot":
				if args.size() != 1 or args[0]["type"] != TYPE_BOOL:
					return false
			"configure":
				if args.size() != 1 or args[0]["type"] != TYPE_DICTIONARY:
					return false
				if method["return"]["type"] != TYPE_BOOL:
					return false
	return found == 7


func advance(pilot: bool) -> StringName:
	if id.is_empty() or _advancing or not outcome.is_empty():
		return outcome
	_advancing = true
	_step(pilot)
	_advancing = false
	return outcome


## Signals inside advance or report can synchronously close the scene.
## Recheck ownership after each call before reading or publishing anything.
func _active() -> bool:
	if not is_instance_valid(game) or game.is_queued_for_deletion():
		cancel()
	return outcome.is_empty()


func _step(pilot: bool) -> void:
	if not _active():
		return
	ticks += 1
	game.call(&"advance", pilot)
	if not _active():
		return
	var result: StringName = game.get(&"outcome")
	if result.is_empty():
		return
	if result not in FINAL:
		_finish(&"invalid", {})
		return
	var details: Dictionary = game.call(&"report")
	if _active():
		_finish(result, details)


func cancel() -> void:
	if not id.is_empty():
		_finish(&"cancelled", {})


func receipt() -> Dictionary:
	return _receipt.duplicate(true)


func _finish(result: StringName, details: Dictionary) -> void:
	if not outcome.is_empty():
		return
	outcome = result
	_receipt = {
		"schema": SCHEMA,
		"id": id,
		"outcome": String(result),
		"ticks": ticks,
		"mission": details.duplicate(true),
	}
	settled.emit(receipt())


## Movie Maker needs a tail with the picture still mounted and the mixer empty.
## The mission has stopped advancing before we release its streaming players.
func release_movie_audio() -> void:
	if outcome.is_empty() or not is_instance_valid(game):
		return
	for child: Node in game.find_children("*", "", true, false):
		if (
			child is AudioService
			or child is AudioStreamPlayer
			or child is AudioStreamPlayer3D
			or child is AudioStreamPlayer2D
		):
			child.queue_free()
