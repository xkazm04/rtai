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
			out.append(StreetWalkerCards.DIR + art + "/" + file)
		out.append_array(RivetStripWarm.paths(art, none))
	return out
