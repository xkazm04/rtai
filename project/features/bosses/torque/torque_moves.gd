class_name TorqueMoves
extends BossMoves
## Torque's duel (docs/bosses/torque.md): attack rows in bosses.json, his own moves in torque.json.

const WALL_KICK: StringName = &"wall_kick"
const BURST: StringName = &"rivet_burst"
const SPIN: StringName = &"spin_kick"
const PHRASE_STREAM: StringName = &"boss_torque_phrase"

var tuning: TorqueTuning = TorqueTuning.shipped()
var sight: TorqueAim = TorqueAim.new()
var heat: TorqueHeat = TorqueHeat.new(tuning)
var hop: TorqueHop = TorqueHop.new(tuning)
var car_kicks: int = 0
var bursts_stopped: int = 0
var phrase: TorquePhrase = null
var feet: TorqueFootwork = TorqueFootwork.new(tuning)
var ward: TorqueWard = TorqueWard.new(tuning)
var mind: TorqueRead = TorqueRead.new(tuning)
var opened_at: int = -1  # the phrase (TorquePhrase.phrases) whose opener was already tried
var squared_at: int = -1
var hurt_seen: int = -1000000  # Rivet's last blow already counted (TorqueDuel.watch)
var kick_at: Vector2 = Vector2.INF  # the told wall-kick's kick-off point (INF: a plain leap)
var lot: TorqueLot = TorqueLot.new()
var reel: TorqueReel = TorqueReel.new()
var shove: TorqueShove = TorqueShove.from_flags()  # n40 duel: off unless DuelN40
var way: TorqueWay = TorqueWay.new(tuning)  # n45: inert unless --torque-walls-n45
var pin: TorquePin = TorquePin.new(tuning)  # n45: inert unless --torque-pin-n45
var _kick_from: Vector2 = Vector2.ZERO
var _dashes_seen: int = 0
var _reg: RngRegistry = null
var _active_t: int = 0
var _began: int = -1
var _blocked: int = 0


func bind(f: BossFight, rng: RngRegistry) -> void:
	_reg = rng
	lot.park(f.spec.arena, f.body.pos - f.spec.arena.boss_at, tuning)
	heat.own_stance(f)
	var err: Error = f.attack_windup.connect(_on_windup.bind(f))
	assert(err == OK)
	err = f.attack_recovered.connect(_on_recovered.bind(f))
	assert(err == OK)


func solids() -> Array[Rect2]:
	return lot.cars


func phase_entered(f: BossFight, _phase: int) -> void:
	if f.brain != null:
		sight.configure(f)


func track_windup(f: BossFight, target: Vector2) -> void:
	sight.follow(f, target, tuning.spin_short_m)
	way.follow(f, kick_at)
	pin.land(f)


func tick(f: BossFight, target: Vector2, target_r: float) -> float:
	TorqueCover.pull(f, target, target_r, way)
	heat.step(f)
	if f.state == BossFight.State.ACTIVE:
		_active_t = f.t
	if phrase != null:
		TorqueDuel.watch(self, f)
	pin.step(f, target, target_r)
	way.run_up(f, _kick_from, kick_at)
	return 0.0


func brain_step(f: BossFight, brain: BossBrain) -> void:
	var read: BossRead = brain.seen
	if phrase == null:  # unbound (a bare fight in a test)
		_reg = _reg if _reg != null else RngRegistry.new(0)
		phrase = TorquePhrase.new(tuning, _reg.stream(PHRASE_STREAM))
		squared_at = f.now() + tuning.intro_ticks  # the fight opens on a beat: he squares up
		f.dazed = tuning.intro_ticks
	if hop.hopping():  # the breath's clock runs through it
		phrase.step(true, false)
		hop.fly(f, read)
		return
	if hop.wants(f, read, reeling() or reel.winded):
		hop.begin(f.now(), heat.hot(), phrase.slip(tuning.hop_side_p, tuning.hop_side_deg))
		heat.add(tuning.heat_per_dash, f.phase)
		return
	if TorqueDuel.breathes(self, f, brain):
		return
	var from: Vector2 = f.body.pos
	super.brain_step(f, brain)
	feet.unstick(f, brain, from, keep_m)
	pin.hold(f, from)
	way.look(f)
	_began = f.now() if TorqueDuel.opens(self, f, brain) else _began
	if brain.mover.dashes != _dashes_seen:
		_dashes_seen = brain.mover.dashes
		heat.add(tuning.heat_per_dash, f.phase)
	if brain.mover.lunging() and read.dist > 0.01:
		var side: float = 1.0 if (f.now() / tuning.zig_half) % 2 == 0 else -1.0
		f.body.pos += (read.rel / read.dist).orthogonal() * side * tuning.zig_mps * SimClock.TICK_DT


func holds_pick(f: BossFight, _brain: BossBrain) -> bool:
	return phrase != null and (phrase.holds() or feet.stepping() or _began == f.now())


func pick_k(id: StringName) -> float:
	return 0.0 if way.shut(id) else mind.fade(id)


func active_step(f: BossFight, target: Vector2, target_r: float) -> bool:
	var struck: bool = super.active_step(f, target, target_r)
	if not struck or f.brain == null:
		return struck
	if f.brain.seen.los_blocked:
		bursts_stopped += 1 if f.attack.id == BURST and not f.landed else 0
		return false
	return true


func reeling() -> bool:
	return phrase != null and phrase.breathing() and phrase.rebuffed


func squaring_up(f: BossFight) -> bool:
	return f.now() < squared_at


func hopping() -> bool:
	return hop.hopping()


func kick_leaping(f: BossFight) -> bool:  # in the air: its second half, or all with no car
	if f.state != BossFight.State.WINDUP or f.attack.id != WALL_KICK:
		return false
	var dart: int = maxi(roundi(float(f.attack.windup) * tuning.kick_share), 1)
	return kick_at == Vector2.INF or f.t > dart


func telemetry() -> Dictionary:
	return {
		"overheats": heat.overheats,
		"hops": hop.count,
		"car_kicks": car_kicks,
		"bursts_stopped": bursts_stopped,
		"phrases": phrase.phrases if phrase != null else 0,
		"breaths_cut": phrase.breaths_cut if phrase != null else 0,
		"holds": phrase.holds_made if phrase != null else 0,
		"steps": feet.steps,
		"detours": feet.detours,
		"warded": ward.turned,
		"read": mind.top(),
		"opened": mind.opened.duplicate(),
		"reels": reel.count,
	}


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	heat.write_state(out)
	hop.write_state(out)
	if phrase != null:
		phrase.write_state(out)
		out.put_32(feet.step_left)
		out.put_float(hop.turn)
		out.put_32(squared_at)
		out.put_32(feet.detours)
		ward.write_state(out)
		mind.write_state(out)
		reel.write_state(out)
		shove.write_state(out)
		way.write_state(out)
	pin.write_state(out)


func _on_recovered(attack: StringName, f: BossFight) -> void:  # a parried one was cut short
	if phrase == null or f.attack == null:
		return
	var parried: bool = f.attack.damage > 0.0 and _active_t < f.attack.active
	heat.add(tuning.heat_per_parry if parried else 0.0, f.phase)
	var blocked: bool = f.brain != null and f.brain.blocked > _blocked
	_blocked = f.brain.blocked if f.brain != null else 0
	var clean: bool = f.landed and not parried and not blocked
	mind.blow(attack, TorqueDuel.answer_of(f, parried, blocked), clean, f.attack.damage > 0.0)
	phrase.blow_done(f.phase, heat.hot(), attack in tuning.enders, parried)


func _on_windup(attack: StringName, f: BossFight) -> void:
	heat.add(tuning.heat_per_attack, f.phase)
	kick_at = Vector2.INF
	if attack == SPIN:
		TorqueAim.land_short(f, tuning.spin_short_m)
		pin.land(f)
	if attack != WALL_KICK:
		return
	_kick_from = f.body.pos
	kick_at = way.begin_kick(f, lot)
	car_kicks += 1 if kick_at != Vector2.INF else 0
