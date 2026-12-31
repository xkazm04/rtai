class_name SoundFight
extends RefCounted
## n45 sound-gaps (dev): the events of one fight for SoundEyes. The arena's own signals (a wound,
## a kill, a blow on a shield, a parry, a stance broken), and what is only state, by its edges:
## rounds that appear and end, a foe's wind-up and the end of his swing, Rivet's swings, misses,
## rolls and reloads, the boss's wind-ups and strikes.

## (kind, weapon or detail, Rivet did it)
var _note: Callable
var _arena: CombatArena = null
var _fights: Array[BossFight] = []
var _shots: Dictionary[Shot, bool] = {}
var _swing: Dictionary[int, int] = {}
var _tell: Dictionary[int, int] = {}
var _starts: int = -1
var _tick: int = -1


func _init(note: Callable) -> void:
	_note = note


func step(stage: CollectCallStage) -> void:
	if stage.arena != _arena:
		_meet(stage.arena)
	_meet_bosses(stage as ArenaStage)
	if _arena.tick == _tick:
		return
	_tick = _arena.tick
	_rounds()
	_foes()
	_hands(stage)


@warning_ignore_start("return_value_discarded")


func _meet(arena: CombatArena) -> void:
	_arena = arena
	arena.wounded.connect(func(_v: Fighter, w: StringName) -> void: _note.call(&"wound", w, true))
	arena.kill_landed.connect(
		func(_v: Fighter, w: StringName, _d: Vector2, _a: Vector2, _k: StringName) -> void:
			_note.call(&"kill", w, true)
	)
	arena.damaged.connect(_on_damaged)
	arena.deflected.connect(
		func(_a: Vector2, _b: Vector2) -> void: _note.call(&"deflect", "", true)
	)
	MeleeContact.blocks(arena).landed.connect(
		func(_v: Fighter, w: StringName) -> void: _note.call(&"shield_block", w, true)
	)
	if arena.duel == null:
		return
	arena.duel.parried.connect(
		func(_a: Vector2, _b: Vector2) -> void: _note.call(&"parry", "", true)
	)
	if arena.duel.stance != null:
		var tally: StanceTally = arena.duel.stance.tally
		tally.broke.connect(func(_f: Fighter) -> void: _note.call(&"stance_break", "", true))
		tally.finished.connect(
			func(_f: Fighter, _a: Vector2) -> void: _note.call(&"stance_finish", "", true)
		)


func _on_damaged(v: Fighter, _n: float, w: StringName, _a: Vector2, _k: float) -> void:
	if v == _arena.rivet:
		_note.call(&"rivet_hurt", w)


func _meet_bosses(stage: ArenaStage) -> void:
	if stage == null:
		return
	for hook: ArenaHook in stage.hooks:
		var boss: BossHook = hook as BossHook
		if boss == null or boss.fight == null or _fights.has(boss.fight):
			continue
		_fights.append(boss.fight)
		boss.fight.attack_windup.connect(func(a: StringName) -> void: _note.call(&"boss_windup", a))
		boss.fight.attack_active.connect(func(a: StringName) -> void: _note.call(&"boss_strike", a))
		boss.fight.phase_changed.connect(
			func(_i: int, id: StringName) -> void: _note.call(&"boss_phase", id)
		)
		boss.fight.defeated.connect(func() -> void: _note.call(&"boss_down", ""))


@warning_ignore_restore("return_value_discarded")


func _rounds() -> void:
	var live: Dictionary[Shot, bool] = {}
	for s: Shot in _arena.shots:
		live[s] = true
		if not _shots.has(s):
			_note.call(&"shot", s.weapon, s.from_rivet)
	for s: Shot in _shots:
		if not live.has(s):
			_note.call(&"shot_end", s.weapon, s.from_rivet)
	_shots = live


func _foes() -> void:
	for h: Fighter in _arena.hostiles:
		if not h.alive() or h.brain_owned:
			continue
		var kind: String = String(h.archetype) if h.archetype != &"" else "guard"
		var was: int = _swing.get(h.id, 0)
		if h.swing_left > was:
			_note.call(&"foe_windup", kind)
		elif was > 0 and h.swing_left == 0:
			_note.call(&"foe_swing", kind)
		_swing[h.id] = h.swing_left
		if h.tell_left > _tell.get(h.id, 0):
			_note.call(&"foe_tell", kind)
		_tell[h.id] = h.tell_left


func _hands(stage: CollectCallStage) -> void:
	var read: RivetRead = RivetRead.of(_arena)
	if read == null or stage.pilot == null:
		return
	if read.rolled:
		_note.call(&"roll", "", true)
	for id: StringName in read.events:
		if id != RivetRead.ROLL_END:
			_note.call(StringName("rivet_" + String(id)), "", true)
	var combo: MeleeCombo = stage.pilot.melee.combo
	if _starts >= 0 and combo.starts != _starts:
		_note.call(&"swing", combo.table.id, true)
	_starts = combo.starts
