class_name SettingsOverrides
extends RefCounted
## `--settings=<id>:<value>,...` (UX-04): in-memory overrides of settings.json keys for films and
## before/after takes, never saved. `--settings=defaults` swaps in a memory store with the table
## defaults (the settings files are not read). Values: true/false/on/off for a bool, a number for
## a float or numeric enum, else the option's word. A bad pair is skipped and named in the result.


## Applies `spec` to the shared store; returns the pairs it could not apply ("" spec: none).
static func apply(spec: String) -> PackedStringArray:
	var bad: Array[String] = []
	if spec == "":
		return PackedStringArray()
	if spec == "defaults":
		SettingsStore.set_shared(SettingsStore.open("", ""))
		return PackedStringArray()
	var store: SettingsStore = SettingsStore.shared()
	for pair: String in spec.split(",", false):
		var at: int = pair.find(":")
		var id: StringName = StringName(pair.left(at)) if at > 0 else &""
		if id == &"" or not store.keys.has(id):
			bad.append(pair)
			continue
		var v: Variant = parse(store.keys.type_of(id), pair.substr(at + 1))
		if v == null or store.keys.clamp_value(id, v) == null:
			bad.append(pair)
			continue
		store.override(id, v)
	return PackedStringArray(bad)


static func parse(type: String, text: String) -> Variant:
	match type:
		"bool":
			if text in ["true", "on", "1"]:
				return true
			return false if text in ["false", "off", "0"] else null
		"float":
			return text.to_float() if text.is_valid_float() else null
	return text.to_float() if text.is_valid_float() else text
