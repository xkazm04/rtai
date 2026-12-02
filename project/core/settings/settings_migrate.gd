class_name SettingsMigrate
extends RefCounted
## One-time read of the v1 settings (`gtai.player-settings/1`, `user://settings.json`) into a
## SettingsStore (SAV-10 v2). The v1 file stays untouched, so deleting the v2 files re-migrates.
## Mapping: volume -> audio_master, pacing -> frame_pacing, enemy_bars / damage_numbers ->
## hud_*, reduced_motion / frame_cap / rumble / hit_reaction as they are, keys (action -> key
## name) -> binding rows (kind "key", physical_keycode). JSON class only (SEC-02).

const V1_SCHEMA: String = "gtai.player-settings/1"
const V1_PATH: String = "user://settings.json"
const RENAMES: Dictionary[String, StringName] = {
	"volume": &"audio_master",
	"reduced_motion": &"reduced_motion",
	"frame_cap": &"frame_cap",
	"rumble": &"rumble",
	"pacing": &"frame_pacing",
	"enemy_bars": &"hud_enemy_bars",
	"damage_numbers": &"hud_damage_numbers",
	"hit_reaction": &"hit_reaction",
}


## Reads `path` (v1) into `store` and flushes it; false when there is no readable v1 file.
static func from_v1_file(store: SettingsStore, path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary:
		return false
	var d: Dictionary = parser.data
	if not apply_v1(store, d):
		return false
	@warning_ignore("return_value_discarded")
	store.flush()
	return true


## The v1 dictionary `d` into `store` (values clamped by the store; bad fields keep defaults).
static func apply_v1(store: SettingsStore, d: Dictionary) -> bool:
	if d.get("schema") != V1_SCHEMA:
		return false
	for field: String in RENAMES:
		if d.has(field):
			store.set_value(RENAMES[field], d[field])
	var raw: Variant = d.get("keys", {})
	if raw is Dictionary:
		var keys: Dictionary = raw
		store.set_bindings(key_rows(keys))
	return true


## v1 `{"interact": "F"}` -> `[{"action": "interact", "kind": "key", "physical_keycode": ...}]`,
## sorted by action; unknown key names are dropped.
static func key_rows(keys: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var actions: Array = keys.keys()
	actions.sort()
	for action: Variant in actions:
		var name: Variant = keys[action]
		if not name is String:
			continue
		var code: Key = OS.find_keycode_from_string(str(name))
		if code == KEY_NONE:
			continue
		out.append({"action": str(action), "kind": "key", "physical_keycode": int(code)})
	return out
