extends "res://dev/cast/cast_lineup.gd"
## Rendered after the game autoloads are available.

const MAX_TICKS: int = 360
var kinds: Array
var out: String = ""
var pitch: int = 55
var sig: String = ""
var _subject: Fighter
var _plate: TellStillPlate = TellStillPlate.new()


func _ready() -> void:
	_board.free()  # The lineup owns a CanvasLayer; this runner writes its own sheets.
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	ViewMode.select("combo")
	ViewMode.shared().set_pitch(float(pitch))
	ViewMode.shared().art = "p%d" % pitch
	_ppm = 32
	var host: ArenaRigs = _open_wave()
	if host == null:
		_fail("no street host")
		return
	for kind: Array in kinds:
		var label: String = kind[0]
		var id: StringName = kind[1]
		var dist: float = kind[2]
		await _one(label, id, dist)
	var ok: bool = _plate.write(out, pitch, sig, kinds)
	_session.close()
	_scene.free()
	_arena = null
	_session = null
	_clock = null
	await get_tree().process_frame
	get_tree().quit(0 if ok else 1)


func _step() -> void:
	_session.step()
	if _subject != null:
		_subject.pos = MARK  # Keep a walking stride from scoring as an aim pose.
	for h: Fighter in _arena.hostiles:
		if h.pos.distance_to(MARK) > 40.0 and h.alive():
			h.pos = PARK
	_arena.rivet.hp = _arena.rivet.max_hp
	await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _one(label: String, id: StringName, dist: float) -> void:
	for h: Fighter in _arena.hostiles:
		h.pos = PARK
	var squad: ArenaSquad = _arena.squad_ai
	var isolated: bool = (
		id in [&"patrol_cop", &"swat", &"contractor", &"sergeant_mulroney", &"appliance_warden"]
	)
	if isolated:
		squad.clear_wave()
		_arena.shots.clear()
	if id == &"sergeant_mulroney":
		_arena.squad_ai = PrologueSquad.new(_arena.guard_map)  # formation owns his trigger
	var foe: Fighter = _arena.squad_ai.spawn_member(_arena, MARK, id)
	_subject = foe if isolated else null
	_open_pit()
	var mind: SquadMind = _arena.squad_ai.mind_for(foe)
	if mind.agent.melee():
		mind.agent.cooldown = 30  # n35: it swings on tick 1; hold it for the idle still
	foe.hp = 1000.0
	foe.max_hp = 1000.0
	_plate.shots[label] = {}
	if id == &"sergeant_mulroney":
		await _shotgun(label, foe, mind, dist)
	elif id in [&"patrol_cop", &"swat", &"contractor"] and not label.ends_with("_close"):
		await _gun(label, foe, mind, dist)
	else:
		await _countdown(label, foe, mind, dist)
	_subject = null
	_arena.squad_ai = squad
	foe.hp = 0.0
	foe.pos = PARK


func _countdown(label: String, foe: Fighter, mind: SquadMind, dist: float) -> void:
	var total: int = 0
	var seen: int = 0
	var left_prev: int = 0
	var ticks: Dictionary = {}
	var forced: bool = false
	if label.ends_with("_close"):  # wk 05 GA-19: a close strike starts on tick 1; idle first
		_plate.shots[label]["idle"] = await _snap(foe)
	for t: int in MAX_TICKS:
		_arena.rivet.pos = foe.pos + Vector2.ONE.normalized() * dist
		if forced:
			await _force(foe, mind, total == 0 and left_prev == 0)
		else:
			await _step()
		if t == 150 and total == 0 and foe.archetype != &"appliance_warden":
			forced = true
		var left: int = foe.swing_left + foe.tell_left
		if mind.shield != null and mind.shield.lunge_left > 0:
			left = 0
		if left > 0 and left_prev == 0:
			total = left
			seen = 0
			ticks["onset"] = t
		if left == 0 and total == 0 and t % 10 == 5:
			_plate.shots[label]["idle"] = await _snap(foe)
		if left > 0:
			seen += 1
			if seen == maxi(total / 2, 1) and not _plate.shots[label].has("mid"):
				ticks["mid"] = t
				_plate.shots[label]["mid"] = await _snap(foe)
		elif left_prev > 0 and not _plate.shots[label].has("strike"):
			_plate.shots[label]["strike"] = await _snap(foe)
			ticks["strike"] = t
			break
		left_prev = left
	_record(label, foe, dist, ticks, total)
	_plate.rows[label]["state"] = EnemyAgent.State.keys()[mind.agent.state]
	_plate.rows[label]["forced_state"] = forced


## Photograph the end of one real reload. The own-gun trigger arms the burst on the
## tick after cooldown reaches zero and releases its first round on the following tick.
## Mulroney uses the prologue pellet and pump clock in the same cast view as the street.
func _gun(label: String, foe: Fighter, mind: SquadMind, dist: float) -> void:
	var arch: EnemyRoster.Archetype = mind.agent.arch
	var ticks: Dictionary = {}
	foe.cooldown = arch.weapon.cooldown_ticks
	for t: int in MAX_TICKS:
		_arena.rivet.pos = foe.pos + Vector2(1, 1).normalized() * dist
		await _step()
		var left: int = foe.burst_gap + (foe.cooldown + 2 if foe.burst_left == 0 else 1)
		var fired: bool = mind.agent.shot_tick == _arena.tick
		if left == arch.telegraph_ticks + 1:
			_plate.shots[label]["idle"] = await _snap(foe)
		if left == arch.telegraph_ticks:
			ticks["onset"] = t
		if left == ceili(arch.telegraph_ticks * 0.5):
			_plate.shots[label]["mid"] = await _snap(foe)
			ticks["mid"] = t
		if fired and ticks.has("mid"):
			_plate.shots[label]["strike"] = await _snap(foe)
			ticks["strike"] = t
			break
	_record(label, foe, dist, ticks)


## Isolate the formation's order gate and real pellet clock from the generic squad trigger.
## The first volley after an order has a true idle frame before the gun comes up.
func _shotgun(label: String, foe: Fighter, mind: SquadMind, dist: float) -> void:
	var arch: EnemyRoster.Archetype = mind.agent.arch
	var shotgun: PrologueShotgun = PrologueShotgun.new()
	var due: int = _arena.tick + arch.telegraph_ticks + 12
	var ticks: Dictionary = {}
	foe.facing = Vector2(1, 1).normalized()
	for t: int in arch.telegraph_ticks + 12:
		_arena.rivet.pos = foe.pos + foe.facing * dist
		var now: int = _arena.tick + 1
		var left: int = due - now
		PrologueCommandView.aim_mark(foe, _arena, arch, shotgun.aim_due(due))
		if left == 0:
			shotgun.step(_arena, foe, arch.weapon, now)
		var progress: float = shotgun.pump_progress(now)
		FoeCastView.set_pump(foe, progress, progress == 0.0)
		await _step()
		if left == arch.telegraph_ticks + 1:
			_plate.shots[label]["idle"] = await _snap(foe)
		elif left == arch.telegraph_ticks:
			ticks["onset"] = t
		elif left == ceili(arch.telegraph_ticks * 0.5):
			ticks["mid"] = t
			_plate.shots[label]["mid"] = await _snap(foe)
		elif shotgun.shot_ticks.has(now):
			ticks["strike"] = t
			_plate.shots[label]["strike"] = await _snap(foe)
	_record(label, foe, dist, ticks)


func _record(label: String, foe: Fighter, dist: float, ticks: Dictionary, span: int = -1) -> void:
	if span < 0:
		span = ticks.get("strike", 0) - ticks.get("onset", 0)
	_plate.rows[label] = {
		"archetype": String(foe.archetype),
		"dist_m": dist,
		"tell_ticks": span,
		"tell_s": span * SimClock.TICK_DT,
		"ticks": ticks,
		"forced_state": false,
		"state": "FIRE" if ticks.has("strike") else "NO_SHOT"
	}


func _snap(foe: Fighter) -> Dictionary:
	return await _plate.snap(_view, foe, _scene, _shadow, _arena.rivet.id)


## n35: the studio lay outside the pit bounds, so the real AI never attacked (forced rows).
func _open_pit() -> void:
	var pit: EnemyPit = _arena.squad_ai.pit
	pit.bounds = pit.bounds.expand(MARK + Vector2.ONE * 20.0).expand(MARK - Vector2.ONE * 20.0)


## No attack came from the real AI: set the sim's own tell counter by hand (as the cast pose
## probes do) and let the view draw whatever it draws for it. The AI is not stepped.
func _force(foe: Fighter, mind: SquadMind, first: bool) -> void:
	var arch: EnemyRoster.Archetype = mind.agent.arch
	if first:
		foe.facing = Vector2(1, 1).normalized()
		foe.swing_tick = _arena.tick
		if mind.agent.melee():
			foe.swing_left = arch.telegraph_ticks
		else:
			foe.tell_left = arch.telegraph_ticks
	else:
		foe.swing_left = maxi(foe.swing_left - 1, 0)
		foe.tell_left = maxi(foe.tell_left - 1, 0)
		if foe.swing_left + foe.tell_left == 0 and not mind.agent.melee():
			mind.agent.shot_tick = _arena.tick + 1
	_arena.tick += 1
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
