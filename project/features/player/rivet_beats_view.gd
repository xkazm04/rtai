class_name RivetBeatsView
extends Node
## n39 rivet (`--rivet-feel`): tells RivetBeats what the sim did to Rivet, once per arena tick.
## Signals carry the defence loop (a parry, a broken stance, the finisher), counters the rest
## (turned contacts, hp lost, his own swings). Reads the sim, writes none.

## A blow that costs this much hp tips him all the way; a round tips him LIGHT of that.
const HEAVY_HP: float = 20.0
const LIGHT: float = 0.35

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
var _landed: int = 0
var _paid: int = 0
var _starts: int = 0
var _hp: float = 0.0
var _rolling: bool = false
var _alive: bool = true
var _sway: RivetSway = RivetSway.new()
var _fresh: bool = false
var _logged: RivetBeats.Beat = RivetBeats.Beat.NONE


## Null with the flag off: nothing is added and nothing is drawn differently.
static func attach(layer: Node, arena: CombatArena, rigs: CharacterRigs) -> RivetBeatsView:
	if not RivetBeats.on():
		return null
	var view: RivetBeatsView = RivetBeatsView.new()
	view._arena = arena
	view._rigs = rigs
	view._hp = arena.rivet.hp
	view._sway.bind(layer, arena, rigs.z_index + 1)
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(view._on_damaged)
	view.process_priority = 10  # before PlayerGuardView (11) asks for the guard's row
	layer.add_child(view)
	return view


func bind(guard: PlayerGuard, melee: PlayerMelee, motion: PlayerMotion) -> void:
	_guard = guard
	_melee = melee
	_motion = motion
	_blocks = guard.turned() if guard != null else 0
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
		_sway.step(feel, _arena.rivet, elapsed)
		for i: int in elapsed - int(_fresh):
			feel.step()
		_fresh = false
	if feel.beat != _logged:  # a take's log names the tick of every beat (how the films find them)
		_logged = feel.beat
		Log.info("rivet", "beat %s at %d" % [RivetBeats.Beat.find_key(_logged), _tick])
	feel.swinging = _swinging()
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
			@warning_ignore_start("return_value_discarded")
			_tally.broke.connect(_on_broke)
			_tally.finished.connect(_on_finished)
			@warning_ignore_restore("return_value_discarded")


func _poll() -> void:
	var rivet: Fighter = _arena.rivet
	var blow: Vector2 = rivet.hurt_dir if rivet.hurt_dir != Vector2.ZERO else -rivet.facing
	if rivet.alive() != _alive:
		_alive = rivet.alive()
		if _alive:
			feel.start(RivetBeats.Beat.NONE)
		else:
			feel.on_death(_screen(blow), RivetBeatRows.facing(blow))
		_fresh = true
	if rivet.hp < _hp - 0.001 and rivet.alive():
		var hard: float = clampf((_hp - rivet.hp) / HEAVY_HP, LIGHT, 1.0)
		feel.on_hurt(_screen(blow), hard, RivetBeatRows.facing(blow))
		_fresh = true
	_hp = rivet.hp
	if _guard != null:
		_poll_guard(rivet, _guard.perfect)
	var rolling: bool = _motion != null and _motion.phase == PlayerMotion.Phase.ROLL
	if rolling != _rolling:
		feel.on_roll(rolling)
		_fresh = true
	_rolling = rolling
	_poll_swing(rivet)


## What his guard turned since the last tick: perfectly (Perfect: a deflect or a block the duel
## does not signal), or plainly. The street's pay (PerfectStreet): his next swing is the answer.
func _poll_guard(rivet: Fighter, t: PerfectTiming) -> void:
	var blocks: int = _guard.turned()
	var toward: Vector2 = _screen(rivet.facing)
	if t.landed != _landed and feel.beat != RivetBeats.Beat.PERFECT:
		feel.on_guard(true, true, toward)
		_fresh = true
	elif blocks != _blocks and feel.beat not in [RivetBeats.Beat.PARRY, RivetBeats.Beat.PERFECT]:
		var slab: bool = _guard.melee_blocks != _melee_blocks
		feel.on_guard(false, false, toward, 1.0 if slab else LIGHT)
		_fresh = true
	if t.paid != _paid:
		feel.on_opening(false, toward)
	_landed = t.landed
	_paid = t.paid
	_blocks = blocks
	_melee_blocks = _guard.melee_blocks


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
	feel.on_guard(true, _guard != null and Perfect.parry(_guard.perfect), _screen(back))
	_fresh = true
	_blocks = _guard.turned() if _guard != null else 0
	_landed = _guard.perfect.landed if _guard != null else 0


func _on_broke(foe: Fighter) -> void:
	var before: RivetBeats.Beat = feel.beat
	feel.on_opening(_rolling, _screen(foe.pos - _arena.rivet.pos))
	_fresh = _fresh or feel.beat != before


func _on_finished(_foe: Fighter, at: Vector2) -> void:
	feel.on_finish(_screen(at - _arena.rivet.pos))
	_fresh = true


## His swing landed inside an opening he earned: the answer (--duel-stack sends no finisher).
func _on_damaged(victim: Fighter, _lost: float, _w: StringName, _at: Vector2, _k: float) -> void:
	var answer: bool = feel.beat in [RivetBeats.Beat.WIND, RivetBeats.Beat.LUNGE]
	if victim != _arena.rivet and feel.open_left > 0 and answer:
		_on_finished(victim, victim.pos)


## One of his combo's swings is running in the sim. Not the rig's strike clip: a swing the guard
## cancelled leaves its clip running, and the parry that follows must still show its row.
func _swinging() -> bool:
	return _melee != null and _melee.combo != null and _melee.combo.phase() != MeleeCombo.Phase.NONE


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
