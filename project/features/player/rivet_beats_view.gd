class_name RivetBeatsView
extends Node
## n39 rivet (`--rivet-feel`): tells RivetBeats what the sim did to Rivet, once per arena tick.
## Signals carry the defence loop (the duel's parry, a stance that broke, the finisher's landing),
## counters carry the rest (blocked blows, hp lost, his own swings). Reads the sim, writes none.

## A blow that costs this much hp tips him all the way; a round tips him LIGHT of that.
const HEAVY_HP: float = 20.0
const LIGHT: float = 0.35
## A step longer than this in one tick is a respawn or a warp, not motion (m).
const WARP_M: float = 1.0

var feel: RivetBeats = RivetBeats.new()
var _arena: CombatArena
var _rigs: CharacterRigs
var _guard: PlayerGuard = null
var _melee: PlayerMelee = null
var _motion: PlayerMotion = null
var _duel: Duel = null
var _tally: StanceTally = null
var _combo: MeleeCombo = null
var _tick: int = -1
var _blocks: int = 0
var _melee_blocks: int = 0
var _starts: int = 0
var _hp: float = 0.0
var _rolling: bool = false
var _alive: bool = true
var _pos: Vector2 = Vector2.ZERO
var _step: Vector2 = Vector2.ZERO
## A signal started a beat inside this tick: it draws its first tick before it ages.
var _fresh: bool = false


## Null with the flag off: nothing is added and nothing is drawn differently.
static func attach(layer: Node, arena: CombatArena, rigs: CharacterRigs) -> RivetBeatsView:
	if not RivetBeats.on():
		return null
	var view: RivetBeatsView = RivetBeatsView.new()
	view._arena = arena
	view._rigs = rigs
	view._hp = arena.rivet.hp
	view._pos = arena.rivet.pos
	view.process_priority = 10  # before PlayerGuardView (11) asks for the guard's row
	layer.add_child(view)
	return view


func bind(guard: PlayerGuard, melee: PlayerMelee, motion: PlayerMotion) -> void:
	_guard = guard
	_melee = melee
	_motion = motion
	_blocks = _guard_hits()
	_melee_blocks = guard.melee_blocks if guard != null else 0


func _process(_delta: float) -> void:
	var rig: CutRig = _rigs.rig_for(_arena.rivet.id)
	if rig != null and RivetBeatsDraw.of(rig) != feel:
		rig.set_meta(RivetBeats.META, feel)
	_listen()
	var elapsed: int = clampi(_arena.tick - _tick, 0, 8) if _tick >= 0 else 0
	_tick = _arena.tick
	if elapsed > 0:
		_poll()
		_drift(_arena.rivet, elapsed)
		for i: int in elapsed - int(_fresh):
			feel.step()
		_fresh = false
	feel.swinging = _swinging(rig)
	var bare: bool = rig != null and not rig.gun_out  # the guard rows draw bare claws
	feel.posed = bare and rig.speed_now < 0.4 and not feel.swinging


## The duel is made late in a boss arena (BossDefence.enrol), so the signals are looked up live.
func _listen() -> void:
	if _arena.duel != _duel:
		_duel = _arena.duel
		if _duel != null:
			@warning_ignore("return_value_discarded")
			_duel.parried.connect(_on_parried)
	var tally: StanceTally = _duel.stance.tally if _duel != null and _duel.stance != null else null
	if tally != _tally:
		_tally = tally
		if _tally != null:
			@warning_ignore("return_value_discarded")
			_tally.broke.connect(_on_broke)
			@warning_ignore("return_value_discarded")
			_tally.finished.connect(_on_finished)


func _poll() -> void:
	var rivet: Fighter = _arena.rivet
	if rivet.alive() != _alive:
		_alive = rivet.alive()
		var blow: Vector2 = rivet.hurt_dir if rivet.hurt_dir != Vector2.ZERO else -rivet.facing
		if _alive:
			feel.start(RivetBeats.Beat.NONE)
		else:
			feel.on_death(_screen(blow))
		_fresh = true
	if rivet.hp < _hp - 0.001 and rivet.alive():
		var along: Vector2 = rivet.hurt_dir if rivet.hurt_dir != Vector2.ZERO else -rivet.facing
		feel.on_hurt(_screen(along), clampf((_hp - rivet.hp) / HEAVY_HP, LIGHT, 1.0))
		_fresh = true
	_hp = rivet.hp
	var blocks: int = _guard_hits()
	if blocks != _blocks and feel.beat not in [RivetBeats.Beat.PARRY, RivetBeats.Beat.PERFECT]:
		var slab: bool = _guard.melee_blocks != _melee_blocks
		feel.on_guard(false, false, _screen(rivet.facing), 1.0 if slab else LIGHT)
		_fresh = true
	_blocks = blocks
	_melee_blocks = _guard.melee_blocks if _guard != null else 0
	var rolling: bool = _motion != null and _motion.phase == PlayerMotion.Phase.ROLL
	if rolling != _rolling:
		feel.on_roll(rolling)
		_fresh = true
	_rolling = rolling
	_poll_swing(rivet)


func _poll_swing(rivet: Fighter) -> void:
	if _melee == null:
		return
	var combo: MeleeCombo = _melee.combo
	if combo != _combo:
		_combo = combo
		_starts = combo.starts if combo != null else 0
	if combo == null:
		return
	var before: RivetBeats.Beat = feel.beat
	feel.on_swing(
		combo.starts != _starts, combo.phase() == MeleeCombo.Phase.ACTIVE, _screen(rivet.facing)
	)
	_fresh = _fresh or feel.beat != before
	_starts = combo.starts


func _on_parried(_at: Vector2, back: Vector2) -> void:
	var fresh: bool = (
		_guard != null and _guard.parry != null and _guard.parry.fresh(RivetBeats.PERFECT_TICKS)
	)
	feel.on_guard(true, fresh, _screen(back))
	_fresh = true
	_blocks = _guard_hits()


func _on_broke(foe: Fighter) -> void:
	var before: RivetBeats.Beat = feel.beat
	feel.on_opening(_rolling, _screen(foe.pos - _arena.rivet.pos))
	_fresh = _fresh or feel.beat != before


func _on_finished(_foe: Fighter, at: Vector2) -> void:
	feel.on_finish(_screen(at - _arena.rivet.pos))
	_fresh = true


func _guard_hits() -> int:
	return _guard.melee_blocks + _guard.deflects if _guard != null else 0


## A swing of the combo, or any strike clip his rig still shows (the claw, the shock).
func _swinging(rig: CutRig) -> bool:
	var combo: bool = (
		_melee != null and _melee.combo != null and _melee.combo.phase() != MeleeCombo.Phase.NONE
	)
	if rig == null:
		return combo
	return combo or rig.clips.strike_t >= 0.0 or rig.clips.active() == RigClips.Clip.PUNCH


## His acceleration over the tick, from where the sim put him (a respawn or a warp is no motion).
func _drift(rivet: Fighter, ticks: int) -> void:
	var step: Vector2 = (rivet.pos - _pos) / float(ticks)
	_pos = rivet.pos
	if step.length() > WARP_M:
		step = Vector2.ZERO
		_step = Vector2.ZERO
	var acc: Vector2 = (step - _step) / (SimClock.TICK_DT * SimClock.TICK_DT)
	_step = step
	var k: float = ViewMode.shared().ground_k()
	for i: int in ticks:
		feel.drift(Vector2(acc.x, acc.y * k))


## A ground direction (m) as a screen direction of at most unit length.
static func _screen(ground: Vector2) -> Vector2:
	if ground.length_squared() < 0.000001:
		return Vector2.ZERO
	var unit: Vector2 = ground.normalized()
	return Vector2(unit.x, unit.y * ViewMode.shared().ground_k())


func _exit_tree() -> void:
	var rig: CutRig = _rigs.rig_for(_arena.rivet.id) if is_instance_valid(_rigs) else null
	if rig != null and RivetBeatsDraw.of(rig) == feel:
		rig.remove_meta(RivetBeats.META)
