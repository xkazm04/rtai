class_name SettingsStore
extends RefCounted
## The player's settings on SAV-10 (no autoload, ARC-02: `shared()` like DeviceProfile): values
## deep-merged over the key table's defaults (SettingsKeys), clamped, unknown keys ignored. Device
## keys + bindings in `user://device/settings.json` (never synced), profile keys in
## `<profile>/prefs.json` (SAV-06), each written by SettingsFile (SAV-03) 1 s after the last
## change (`poll`) or at once (`flush`, quit). A corrupt file queues one notice key.
## `override` values (--settings) win in memory and are never saved.

signal changed(id: StringName)

const DEVICE_SCHEMA: String = "gtai.settings/2"
const PROFILE_SCHEMA: String = "gtai.prefs/1"
const DEVICE_PATH: String = "user://device/settings.json"
const PREFS_FILE: String = "prefs.json"
const DEBOUNCE_MS: int = 1000
const NOTICE_CORRUPT: StringName = &"SETTINGS__RESET_CORRUPT"

static var _shared: SettingsStore = null

var keys: SettingsKeys = null
var device_path: String = ""
var profile_path: String = ""
var clock: Callable = Time.get_ticks_msec  # test seam: stamps changes (ms)
var writes: int = 0  # files written so far (tests count the debounce with it)

var _values: Dictionary[StringName, Variant] = {}
var _overrides: Dictionary[StringName, Variant] = {}
var _bindings: Array[Dictionary] = []
var _dirty: Dictionary[String, bool] = {}
var _changed_ms: int = -1
var _notice: StringName = &""


## The one store every mode reads, loaded once from the real files (v1 migrated on first run).
static func shared() -> SettingsStore:
	if _shared == null:
		_shared = open(DEVICE_PATH, Platform.profile_dir().path_join(PREFS_FILE))
		if not FileAccess.file_exists(DEVICE_PATH):
			@warning_ignore("return_value_discarded")
			SettingsMigrate.from_v1_file(_shared, SettingsMigrate.V1_PATH)
	return _shared


## Replaces the shared store (tests, `--settings=defaults`); null drops it so shared() reloads.
static func set_shared(store: SettingsStore) -> void:
	_shared = store


## A store over `device` and `profile` paths ("" = memory only, never written).
static func open(
	device: String, profile: String, table: SettingsKeys = SettingsKeys.shipped()
) -> SettingsStore:
	var store: SettingsStore = SettingsStore.new()
	store.keys = table
	store.device_path = device
	store.profile_path = profile
	store._load()
	return store


func b(id: StringName) -> bool:
	return value(id) == true


func f(id: StringName) -> float:
	var v: Variant = value(id)
	if not (v is float or v is int):
		return 0.0
	var x: float = v
	return x


func i(id: StringName) -> int:
	return roundi(f(id))


func s(id: StringName) -> String:
	return str(value(id))


func value(id: StringName) -> Variant:
	if _overrides.has(id):
		return _overrides[id]
	return _values.get(id)


## Sets `id` (clamped, illegal ignored); a change clears its override and arms the 1 s write.
func set_value(id: StringName, v: Variant) -> void:
	if not keys.has(id):
		return
	var legal: Variant = keys.clamp_value(id, v)
	if legal == null:
		return
	var overridden: bool = _overrides.erase(id)
	if _values.get(id) == legal and not overridden:
		return
	_values[id] = legal
	_touch(keys.scope_of(id))
	changed.emit(id)


## In memory only (films, before/after takes): wins over the saved value, never written.
func override(id: StringName, v: Variant) -> void:
	var legal: Variant = keys.clamp_value(id, v) if keys.has(id) else null
	if legal != null:
		_overrides[id] = legal
		changed.emit(id)


func overrides() -> Dictionary[StringName, Variant]:
	return _overrides.duplicate()


func bindings() -> Array[Dictionary]:
	return _bindings.duplicate(true)


## The binding rows (SAV-10); a malformed row is dropped.
func set_bindings(rows: Array) -> void:
	_bindings = SettingsFile.clean_bindings(rows)
	_touch("device")
	changed.emit(&"bindings")


## Back to the default: one key, or (id = &"") every key and the bindings.
func reset(id: StringName = &"") -> void:
	if id != &"":
		if keys.has(id):
			set_value(id, keys.default_of(id))
		return
	for k: StringName in keys.ids:
		set_value(k, keys.default_of(k))
	if not _bindings.is_empty():
		set_bindings([])


## Writes the dirty files once DEBOUNCE_MS passed since the last change.
func poll(now_ms: int) -> void:
	if not _dirty.is_empty() and now_ms - _changed_ms >= DEBOUNCE_MS:
		@warning_ignore("return_value_discarded")
		flush()


func pending() -> bool:
	return not _dirty.is_empty()


## Writes every dirty file now (SAV-03); returns the first error.
func flush() -> Error:
	var err: Error = OK
	for scope: String in _dirty.keys():
		var path: String = device_path if scope == "device" else profile_path
		if path == "":
			continue
		var wrote: Error = SettingsFile.write(path, _body(scope))
		writes += 1
		if wrote != OK and err == OK:
			err = wrote
	_dirty.clear()
	return err


## The notice to show once (a corrupt file was reset), then &"".
func take_notice() -> StringName:
	var out: StringName = _notice
	_notice = &""
	return out


func _touch(scope: String) -> void:
	_dirty[scope] = true
	_changed_ms = clock.call()


func _body(scope: String) -> Dictionary:
	var body: Dictionary = {"values": keys.pick(_values, scope)}
	body["schema"] = DEVICE_SCHEMA if scope == "device" else PROFILE_SCHEMA
	if scope == "device":
		body["bindings"] = _bindings
	return body


func _load() -> void:
	for id: StringName in keys.ids:
		_values[id] = keys.default_of(id)
	var device: Dictionary = _read(device_path, DEVICE_SCHEMA)
	var profile: Dictionary = _read(profile_path, PROFILE_SCHEMA)
	keys.merge(_values, device.get("values", {}), "device")
	keys.merge(_values, profile.get("values", {}), "profile")
	var raw: Variant = device.get("bindings", [])
	var rows: Array = raw if raw is Array else []
	_bindings = SettingsFile.clean_bindings(rows)


func _read(path: String, schema: String) -> Dictionary:
	var got: Dictionary = SettingsFile.read(path, schema)
	if got["corrupt"]:
		_notice = NOTICE_CORRUPT
	return got["data"]
