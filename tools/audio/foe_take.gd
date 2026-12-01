extends "res://dev/gauntlet/gauntlet.gd"
## Capture fixture, copied into a scratch Movie Maker project. A first-wave roster of one
## lets the viewer hear a single identifiable attacker. Nothing here schedules a sound.

var target: StringName = StringName(OS.get_environment("GTAI_AUDIO_KIND"))
var distance_m: float = OS.get_environment("GTAI_AUDIO_DISTANCE").to_float()
var sound: StageAudio
var subject: Fighter
var heard: Dictionary = {}


func _open_view(film: bool) -> void:
	camera_ppm = OS.get_environment("GTAI_TAKE_PPM").to_float()
	if target == &"street":
		while run.wave < 5 and not waves.done and session.tick() < RUN_TICKS:
			session.step()
		if run.wave != 5:
			Log.error("foe-audio", "bot did not reach wave five")
			get_tree().quit(1)
			return
		Log.info("foe-roster", JSON.stringify(run.waves.back()["enemies"]))
		super._open_view(film)
		sound = StageAudio.attach(self, session.stage, null, Events, run.seed)
		return
	_place_subject()
	super._open_view(film)
	view.focus = session.street.current().road_bounds(1.0).get_center()
	sound = StageAudio.attach(self, session.stage, null, Events, run.seed)


func _place_subject() -> void:
	var composer: GauntletComposer = waves._composer
	composer.tiers.clear()
	composer.tiers[target] = 1
	composer.costs[target] = composer.budget(1)
	composer.boss_every = 1 if target == GauntletComposer.BOSS else 5
	var arena: CombatArena = session.stage.arena
	session.world.loop().set_input(InputSource.new())
	arena.rivet.pos = Vector2(session.street.current().end_x() + 1.0, 0)
	session.step()
	subject = arena.hostiles.back()
	assert(subject.archetype == target)
	var centre: Vector2 = session.street.current().road_bounds(1.0).get_center()
	subject.pos = centre + Vector2.RIGHT * distance_m * 0.5
	subject.facing = Vector2.LEFT
	if arena.squad_ai.mounts.anchors.has(subject):
		arena.squad_ai.mounts.pin(subject)
	arena.rivet.pos = centre - Vector2.RIGHT * distance_m * 0.5
	arena.rivet.facing = Vector2.RIGHT


func _process(_delta: float) -> void:
	if sound == null or session == null:
		return
	if heard != sound.service.played:
		heard = sound.service.played.duplicate()
		Log.info("foe-audio", "%s tick=%d %s" % [target, session.tick(), JSON.stringify(heard)])


func _exit_tree() -> void:
	if sound != null:
		Log.info("foe-mix", "%s %s" % [target, JSON.stringify(heard)])
	super._exit_tree()
