class_name FirstKillWarm
extends RefCounted
## n40 impact: the files a fight's FIRST kill still loaded on the main thread after FightWarm (a
## `--verbose` gauntlet run, seed 1, n40 on: "Completed load ... at thread -1" from the first kill
## on): the floor pickup's showcase picture the dropped rifle is drawn with, the quest dead strip
## and the contractor card GroundDropShowcase asks when it measures the body, Rivet's guard strip,
## the rounds' hit cells (GunFxImpactCells), the n39 street robots' card sheets (NewFoeCard: a
## 40-51 ms load on the frame a pouncer, winch or lobber first arrives), and the cue sounds
## (SoundBank loads a take on its first play: the kill punch, the blood spurt, the impact thuds).
## Asked of a worker at the fight's attach (FightWarm), so the kill finds them loaded. Only WHEN a
## load runs moves (the same resource comes back), never a pixel or a sound.
## On by default since d40 (ImpactN40.warm: `--warm-kills=off` is the before).

const SFX: String = "res://assets/audio/sfx/"


## Every path to ask for `art` ("p55" / "p70"), in a fixed order, that exists.
static func paths(art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var form: String = WeaponShowcase.form_of(ViewMode.shared())
	if form != "":
		var pickup: StringName = ArsenalTable.shipped().art_id(GroundDropShowcase.PICKUP)
		_add(out, WeaponShowcase.path_of(pickup, form))
	_add(out, StreetQuestDeadPlan.PATH)
	_add(out, str(StreetQuestCards.GUARD.get(art, "")))
	_add(out, StreetWalkerCards.DIR + art + "/" + PlayerGuardPose.STRIP)
	for file: String in GunFxImpactCells.FILES.values():  # a round's hit on the street / a body
		_add(out, GunFxImpactCells.DIR + file)
	for kind: StringName in NewFoes.KINDS:  # a robot wave's card sheet, loaded on its arrival frame
		_add(out, NewFoeCard.ART % kind)
		if NewFoesN40.on():  # d40: its slumped card, loaded on its first break (20-30 ms)
			_add(out, NewFoeDown.ART % kind)
	for file: String in ResourceLoader.list_directory(SFX):
		if file.ends_with(".wav") or file.ends_with(".ogg"):
			_add(out, SFX + file)
	return out


## The shipped modes get the fight entries' warm: FightWarm was mounted only by dev entries
## (FightFrames: the gauntlet, the arena, survival, the range), so the game's own fights decoded
## every kill strip and sound on the kill's frame. CollectCallView (quest 1, the prologue's view,
## the free-roam fight's view) mounts it with its stage (an object with `arena`); no stage or no
## arena yet (the view's own tests) mounts nothing.
static func mount(parent: Node, stage: Object = null) -> void:
	if not ImpactN40.warm() or stage == null:
		return
	var got: Object = stage.get("arena") if "arena" in stage else null
	var arena: CombatArena = got as CombatArena
	if arena != null:  # a frame later: a dev entry's own FightWarm (FightFrames) may be on it
		FirstKillWarm._late.bind(parent, arena).call_deferred()


## Mounts the warm for `arena` unless a FightWarm in the tree already warms it (the gauntlet's
## view is a CollectCallView too, and its entry mounts one: two would build every list twice).
static func _late(parent: Node, arena: CombatArena) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	for n: Node in parent.get_tree().root.find_children("FightWarm*", "", true, false):
		if n is FightWarm and (n as FightWarm).arena == arena:
			Log.info("impact", "kill warm: the entry's own FightWarm warms this fight")
			return
	FightWarm.attach(parent, arena)
	Log.info("impact", "kill warm mounted on %s" % parent.name)


## FightWarm.attach's one hook: the baked outlines and the kill rows parse, the cold files are
## asked and the shaders drawn, behind the load, not at a kill.
static func attach(warm: FightWarm) -> void:
	KillOutlines.warm()
	if ImpactN40.warm():  # signature_kills' extra rows: a 4.7 ms parse, on the first kill's frame
		@warning_ignore("return_value_discarded")
		KillTrackRows.of(&"")
	@warning_ignore("return_value_discarded")
	ask(warm.view_art)
	@warning_ignore("return_value_discarded")
	ShaderWarm.attach(warm)
	if ImpactN40.warm():  # d40: the boss pitch's car atlas, swapped in as a boss engages
		@warning_ignore("return_value_discarded")
		WarmArts.ask_boss_atlas()


## Asks a worker for each of `paths(art)` (none headless: the dummy renderer is not thread-safe).
## Returns how many were asked.
static func ask(art: String) -> int:
	if not ImpactN40.warm() or art.is_empty() or not TextureThreads.allowed():
		return 0
	var n: int = 0
	for path: String in paths(art):
		if ResourceLoader.load_threaded_request(path) == OK:
			n += 1
	return n


static func _add(out: PackedStringArray, path: String) -> void:
	if not path.is_empty() and not out.has(path) and ResourceLoader.exists(path):
		@warning_ignore("return_value_discarded")
		out.append(path)
