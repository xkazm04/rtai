class_name FuzzBodyRules
extends RefCounted
## The bodies' half of FuzzRules: numbers stay finite, nobody lives inside a wall, outside the
## street or in two places in one tick, and a living foe does something.

const IN_WALL_M: float = 0.2
const IN_WALL_TICKS: int = 30
const OUTSIDE_M: float = 1.0
const OUTSIDE_TICKS: int = 180
const JUMP_M: float = 1.6
const STEP_M: float = 0.3
## A blow may throw a body, but not further than this in one tick: more is seen as a jump.
const SNAP_M: float = 0.75
const DASH_M: float = 1.1  # his own dash is 0.85 m a tick at its fastest
const CORPSE_M: float = 0.8
const IDLE_TICKS: int = 25 * SimClock.TICK_RATE
const IDLE_M: float = 0.6
const POST_REACH_M: float = 8.0
const FAR_M: float = 28.0
const DEAF_TICKS: int = 90
const DEAF_M: float = 0.15


class Track:
	var pos: Vector2
	var hp: float
	var anchor: Vector2
	var anchor_tick: int
	var walled: int = 0
	var outside: int = 0
	var seen: int


var _play: WavePlay
var _note: Callable
var _saw: Callable
var _tracks: Dictionary[int, Track] = {}
var _push_from: Vector2
var _push_dir: Vector2
var _push_ticks: int = 0


func _init(play: WavePlay, note: Callable, saw: Callable) -> void:
	_play = play
	_note = note
	_saw = saw


func check(word: int) -> void:
	var arena: CombatArena = _play.session.stage.arena
	var tick: int = _play.session.tick() - 1
	_body(arena.rivet, "rivet", tick)
	_deaf(arena.rivet, TickInput.unpack(word))
	var ids: Dictionary[int, bool] = {}
	for foe: Fighter in arena.hostiles:
		if ids.has(foe.id):
			_note.call(&"twin", kind_of(foe), "two bodies with id %d" % foe.id)
		ids[foe.id] = true
		_body(foe, kind_of(foe), tick)
	for shot: Shot in arena.shots:
		if not shot.pos.is_finite() or not shot.vel.is_finite():
			_note.call(&"not_finite", "shot " + String(shot.weapon), "%s %s" % [shot.pos, shot.vel])


static func kind_of(f: Fighter) -> String:
	return String(f.archetype) if f.archetype != &"" else String(f.body_class)


## The living foes' kinds, sorted, each once ("contractor+winch").
func kinds_alive() -> String:
	var kinds: Array[String] = []
	for foe: Fighter in _play.session.stage.arena.hostiles:
		if foe.alive() and not kinds.has(kind_of(foe)):
			kinds.append(kind_of(foe))
	kinds.sort()
	return "+".join(kinds)


func _body(f: Fighter, kind: String, tick: int) -> void:
	if not f.pos.is_finite() or not f.facing.is_finite() or not is_finite(f.hp):
		_note.call(&"not_finite", kind, "pos %s facing %s hp %s" % [f.pos, f.facing, f.hp])
		return
	if f.hp > f.max_hp + 0.01:
		_note.call(&"hp_over", kind, "%.2f of %.2f" % [f.hp, f.max_hp])
	var t: Track = _tracks.get(f.id)
	if t == null or t.seen != tick - 1:
		t = Track.new()
		t.pos = f.pos
		t.hp = f.hp
		t.anchor = f.pos
		t.anchor_tick = tick
		_tracks[f.id] = t
	if t.hp <= 0.0 and f.hp > 0.0:
		_note.call(&"revived", kind, "hp %.2f after death" % f.hp)
	if not f.alive():
		_corpse(f, kind, t)
	else:
		_step(f, kind, t, tick)
		_place(f, kind, t)
		if kind != "rivet":
			_idle(f, kind, t, tick)
	t.pos = f.pos
	t.hp = f.hp
	t.seen = tick


## The dead do not jump as they fall, and do not come to rest inside a wall.
func _corpse(f: Fighter, kind: String, t: Track) -> void:
	_saw.call(&"corpse_jump")
	if t.pos.distance_to(f.pos) > CORPSE_M:
		_note.call(&"corpse_jump", kind, "%s to %s as it fell" % [t.pos, f.pos])
	if not _play.session.stage.walls.boxes.is_empty():
		_saw.call(&"corpse_in_wall")
	var depth: float = _play.session.stage.walls.push_out(f.pos, 0.0).distance_to(f.pos)
	t.walled = t.walled + 1 if depth > IN_WALL_M else 0
	if t.walled > IN_WALL_TICKS:
		_note.call(&"corpse_in_wall", kind, "%.2f m deep at %s" % [depth, f.pos])


## No step crosses a wall, and only a blow throws a body further than JUMP_M in one tick.
func _step(f: Fighter, kind: String, t: Track, tick: int) -> void:
	var step_m: float = t.pos.distance_to(f.pos)
	if step_m < STEP_M:
		return
	var path: String = "%s to %s in one tick" % [t.pos, f.pos]
	if f.hurt_tick >= tick - 1:  # a ghost's blow lands before the arena's own tick turns over
		path += ", thrown by a hit"
		_saw.call(&"snap")
		if (
			step_m > (DASH_M if kind == "rivet" else SNAP_M)
			and not (kind == "rivet" and _ghosting())
		):
			_note.call(&"snap", kind, path)
	elif step_m > JUMP_M and not (kind == "rivet" and _ghosting()):
		_note.call(&"jump", kind, path)
	var stage: ArenaStage = _play.session.stage
	if kind == "rivet" and stage.pilot.motion.vault.owns_move:
		return
	if not stage.walls.boxes.is_empty():
		_saw.call(&"through_wall")
	for box: Rect2 in stage.walls.boxes:
		var core: Rect2 = box.grow(-0.1)
		if core.has_area() and not core.has_point(t.pos) and not core.has_point(f.pos):
			if ArenaWalls._crosses(core, t.pos, f.pos):
				_note.call(&"through_wall", kind, "%s, past %s" % [path, box])


## A ghost form or a deployed ghost may set Rivet down elsewhere (Kerf's blink, Dent's hop off).
func _ghosting() -> bool:
	var ghosts: GhostPilot = _play.session.stage.pilot.ghosts
	var base: bool = ghosts.forms.settled() and ghosts.forms.form_id() == GhostForms.BASE
	return not base or ghosts.deploy.phase != GhostDeploy.Phase.IDLE


func _place(f: Fighter, kind: String, t: Track) -> void:
	var stage: ArenaStage = _play.session.stage
	var over: bool = kind == "rivet" and stage.pilot.motion.vault.owns_move
	if not stage.walls.boxes.is_empty():
		_saw.call(&"in_wall")
	var depth: float = stage.walls.push_out(f.pos, f.radius_m).distance_to(f.pos)
	t.walled = t.walled + 1 if depth > IN_WALL_M and not over else 0
	if t.walled > IN_WALL_TICKS:
		_note.call(&"in_wall", kind, "%.2f m deep at %s for %d ticks" % [depth, f.pos, t.walled])
	var floor_rect: Rect2 = stage.arena.guard_map.region().grow(OUTSIDE_M)
	_saw.call(&"outside")
	t.outside = t.outside + 1 if not floor_rect.has_point(f.pos) else 0
	if t.outside > OUTSIDE_TICKS:
		_note.call(&"outside", kind, "%s, the floor is %s" % [f.pos, floor_rect])


## A foe that neither moves nor attacks for IDLE_TICKS while Rivet lives.
func _idle(f: Fighter, kind: String, t: Track, tick: int) -> void:
	var arena: CombatArena = _play.session.stage.arena
	var mind: SquadMind = arena.squad_ai.minds.get(f.id)
	var acting: bool = f.brain_owned or f.swing_left > 0 or f.burst_left > 0 or f.hurt_tick == tick
	if mind != null:
		acting = acting or mind.agent.shot_tick >= t.anchor_tick or mind.stun_until > tick
	var away: float = f.pos.distance_to(arena.rivet.pos)
	# A turret waits for him to come, and so may anybody he left two screens behind.
	var post: bool = mind != null and mind.agent.arch.speed_mps < 0.1
	var waits: bool = away > (POST_REACH_M if post else FAR_M)
	if acting or waits or f.pos.distance_to(t.anchor) > IDLE_M or not arena.rivet.alive():
		t.anchor = f.pos
		t.anchor_tick = tick
		return
	_saw.call(&"foe_idle")
	if tick - t.anchor_tick > IDLE_TICKS:
		_note.call(&"foe_idle", kind, "at %s, Rivet %.1f m away" % [f.pos, away])


## The stick is held for DEAF_TICKS with open floor ahead, and Rivet does not go.
func _deaf(rivet: Fighter, input: TickInput) -> void:
	var stage: ArenaStage = _play.session.stage
	var stick: Vector2 = Vector2(input.move_x, input.move_y) / float(TickInput.AXIS_MAX)
	var ahead: Vector2 = rivet.pos + stick.normalized() * 0.6
	var open: bool = (
		stick.length() > 0.7
		and rivet.alive()
		and stage.pilot.motion.cover.spot == null
		and stage.walls.push_out(ahead, rivet.radius_m).distance_to(ahead) < 0.01
		and ahead.x < _limit()
		and _clear_of_foes(ahead, rivet.radius_m)
	)
	var turned: bool = stick.dot(_push_dir) < 0.8 * stick.length()  # a bot that dithers
	if not open or turned or rivet.pos.distance_to(_push_from) > DEAF_M:
		_push_from = rivet.pos
		_push_dir = stick.normalized()
		_push_ticks = 0
		return
	_push_ticks += 1
	_saw.call(&"rivet_deaf")
	if _push_ticks > DEAF_TICKS:
		_note.call(&"rivet_deaf", _doing(stage.pilot), "stick %s at %s" % [stick, rivet.pos])


func _clear_of_foes(at: Vector2, radius: float) -> bool:
	for foe: Fighter in _play.session.stage.arena.hostiles:
		if foe.alive() and foe.pos.distance_to(at) < foe.radius_m + radius + 0.1:
			return false
	return true


func _doing(pilot: StagePilot) -> String:
	if pilot.guard != null and pilot.guard.up():
		return "guard"
	if pilot.melee.busy():
		return "melee " + String(pilot.melee.weapon_id)
	if pilot.ghosts.deploy.phase != GhostDeploy.Phase.IDLE:
		return "deploy"
	return String(pilot.ghosts.forms.form_id())


func _limit() -> float:
	var street: GauntletStreet = _play.session.street
	return street.forward_limit if street != null else INF
