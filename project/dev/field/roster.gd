extends RefCounted
## Only checked-in adapters can become side missions. No external path is ever loaded.
const FOLDERS: Dictionary[String, String] = {
	"01": "shift",
	"02": "relay",
	"03": "cloud",
	"04": "exit",
	"05": "minutes",
	"06": "silent",
	"07": "switchyard",
	"08": "dock",
	"09": "rewire",
	"10": "mail",
}
## A session lasts until the player leaves this board. No campaign state is written.
var cleared: Dictionary[String, bool] = {}


func complete(id: String) -> String:
	if not available(id):
		return ""
	cleared[id] = true
	var order: Array[String] = FOLDERS.keys()
	var current: int = order.find(id)
	for step: int in range(1, order.size()):
		var candidate: String = order[(current + step) % order.size()]
		if not cleared.has(candidate) and available(candidate):
			return candidate
	return ""


static func path(id: String) -> String:
	return "res://dev/field/%s/game.tscn" % FOLDERS[id]


static func available(id: String) -> bool:
	return FOLDERS.has(id) and ResourceLoader.exists(path(id), "PackedScene")


static func title(id: String) -> String:
	return TranslationServer.translate(StringName("FIELD__NAME_" + id))


static func genre(id: String) -> String:
	return TranslationServer.translate(StringName("FIELD__GENRE_" + id))
