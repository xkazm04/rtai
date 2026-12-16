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
	"09": "rewire",
	"10": "mail",
}


static func path(id: String) -> String:
	return "res://dev/field/%s/game.tscn" % FOLDERS[id]


static func available(id: String) -> bool:
	return FOLDERS.has(id) and ResourceLoader.exists(path(id), "PackedScene")


static func title(id: String) -> String:
	return TranslationServer.translate(StringName("FIELD__NAME_" + id))


static func genre(id: String) -> String:
	return TranslationServer.translate(StringName("FIELD__GENRE_" + id))
