class_name WarmArts
extends RefCounted
## d40 frames: the art keys a fight's warm-ups ask for. Under the combined view the camera eases
## from the play pitch to the boss pitch as a boss engages and the cards' art key swaps (p70 ->
## p55, ViewPitchEase); the warms asked only the opening key, so on the swap frame Rivet's bare
## run grid (22.8 ms) and later his walk grid (24.3 ms) decoded on the main thread (King duel,
## frames 32 and 228). The boss art is asked too when the view eases.

static var _boss: String = "?"


## The view's art key now, then the combined view's boss art when it differs (fixed order).
static func arts() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray([ViewMode.shared().art])
	var boss: String = boss_art()
	if not boss.is_empty() and not out.has(boss):
		@warning_ignore("return_value_discarded")
		out.append(boss)
	return out


## The combined view's boss art key (`p55`), or "" when the view does not ease (read once).
static func boss_art() -> String:
	if _boss == "?":
		var row: ViewPitch = ViewPitch.of(ViewMode.shared().id)
		_boss = row.boss_art if row.eases() else ""
	return _boss


## Rivet's strips `files` (FightWarm.RIVET) and his bare base strips (RivetStripWarm), per art.
static func rivet_paths(files: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var none: Array[StringName] = []
	for art: String in arts():
		if art.is_empty():
			continue
		for file: String in files:
			@warning_ignore("return_value_discarded")
			out.append(RivetStand.sheet(StreetWalkerCards.DIR + art + "/" + file))  # n45: the drawn one
		out.append_array(RivetStripWarm.paths(art, none))
	return out


## The car card atlas at the boss art, asked of the loader's threads at a fight's attach: the
## arena's parked cars swapped atlas on the pitch-swap frame (VehicleCards.atlas `load()`s it:
## `vehicle_stage_cards.gd` 21-49 ms at frame 31 of the Kronk and Torque duels). Returns the path
## asked, or "".
static func ask_boss_atlas() -> String:
	var boss: String = boss_art()
	var path: String = VehicleCards.DIR % boss if not boss.is_empty() else ""
	if path.is_empty() or not ResourceLoader.exists(path) or not TextureThreads.allowed():
		return ""
	if ResourceLoader.has_cached(path):
		return ""
	return path if ResourceLoader.load_threaded_request(path) == OK else ""
