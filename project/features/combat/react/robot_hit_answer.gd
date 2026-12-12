class_name RobotHitAnswer
extends Node
## A plate kicks on contact. When TypeStagger actually holds the fighter the chassis
## stays compressed until the hold releases. All clocks here belong to the drawing.

const METAL: Shader = preload("res://features/combat/react/plate_recoil.gdshader")
const RELEASE: int = 8
## n39 impact (--impact): how much further the struck plate kicks away from the blow.
const IMPACT_SNAP: float = 1.7


class Blow:
	var tick: int
	var direction: Vector2
	var read: int
	## wk03 CB-04 --robot-jolt: the kick from robot_jolt.json (0 = the n36 extent).
	var kick: float = 0.0


var _arena: CombatArena
var _robots: ArenaRobotRigs
var _blows: Dictionary[Fighter, Blow] = {}
var _metal: ShaderMaterial = ShaderMaterial.new()


static func enabled() -> bool:
	return LaunchArgs.value("--hit-answer") != "off"


func bind(host: ArenaRobotRigs) -> void:
	_robots = host
	_arena = host.arena
	_metal.shader = METAL
	process_priority = host.process_priority + 1
	if RobotHitJolt.on():  # wk03 CB-04: the whole factor of the hit, as the damage number reads it
		@warning_ignore("return_value_discarded")
		_arena.damaged.connect(_jolt)
		return
	@warning_ignore("return_value_discarded")
	_arena.wounded.connect(_wound)


func _wound(h: Fighter, weapon: StringName) -> void:
	if not h.machine or not h.alive():
		return
	var blow: Blow = Blow.new()
	blow.tick = _arena.tick
	blow.direction = _arena.hit_dir.normalized()
	if blow.direction.is_zero_approx():
		blow.direction = _arena.rivet.pos.direction_to(h.pos)
	blow.read = TypeStagger.read(h, weapon)
	_blows[h] = blow


func _jolt(h: Fighter, _amount: float, weapon: StringName, _at: Vector2, k: float) -> void:
	if not h.machine or not h.alive():
		return
	var j: RobotHitJolt = RobotHitJolt.shipped()
	var hit: float = j.kick(h.archetype, weapon, k)
	var b: Blow = _blows.get(h)
	var age: int = _arena.tick - b.tick if b != null else -1
	if b != null and age < j.cap_window_ticks:  # one rising blow, its clock kept
		b.kick = j.add(b.kick, hit, age)
		if j.read(k) == RobotHitJolt.EFFECTIVE:
			b.read = RobotHitJolt.EFFECTIVE
		return
	_wound(h, weapon)
	_blows[h].read = j.read(k)
	_blows[h].kick = hit


## An overload arms the fighter without emitting wounded. Each new lock kicks once.
func overload(h: Fighter, rig: CutRig) -> void:
	var until: int = h.get_meta(MeleeShutdown.PRIMED)
	if rig.get_meta(MeleeShutdown.PRIMED, -1) != until:
		rig.set_meta(MeleeShutdown.PRIMED, until)
		_wound(h, &"electro_baton")


## A resisted plate rings back. A physical stagger keeps the chassis compressed.
static func recoil(age: int, read: int, hold: int) -> float:
	if age < 0:
		return 0.0
	if hold > 0:
		return 1.0 - smoothstep(float(hold), float(hold + RELEASE), float(age))
	if read < 0:
		if age < 4:
			return 1.0 - smoothstep(1.0, 4.0, float(age)) * 1.35
		return -0.35 * (1.0 - smoothstep(4.0, 10.0, float(age)))
	return 1.0 - smoothstep(2.0, 13.0, float(age))


func _process(_delta: float) -> void:
	for h: Fighter in _blows.keys():
		var b: Blow = _blows[h]
		var age: int = _arena.tick - b.tick
		if not h.alive() or age >= TypeStagger.STAGGER_TICKS + RELEASE:
			@warning_ignore("return_value_discarded")
			_blows.erase(h)
			continue
		var rig: CutRig = _robots.rig_for(h.id)
		var card: Sprite2D = RobotDeaths.card_of(rig) if rig != null else null
		if card != null:
			_dress(card, h, b, age)


func _dress(card: Sprite2D, h: Fighter, b: Blow, age: int) -> void:
	var fx: FighterFx = _arena.areas.effect(h) if _arena.areas != null else null
	var hold: int = 0
	if fx != null and h.has_meta(TypeStagger.NEXT):
		hold = clampi(fx.hold_look_until - b.tick, 0, TypeStagger.STAGGER_TICKS)
	var kick: float = recoil(age, b.read, hold)
	if is_zero_approx(kick):
		return
	var extent: float = b.kick if b.kick > 0.0 else (0.19 if hold > 0 else 0.13)
	if ImpactFlag.on():  # n39 impact: the plate snaps further off the blow (0.13 read as no move)
		extent *= IMPACT_SNAP
	var warp: Vector2 = Vector2(b.direction.x, 0.55 + b.direction.y * 0.35) * extent * kick
	if card.flip_h:
		warp.x = -warp.x
	card.material = _metal
	card.set_instance_shader_parameter(&"grid", Vector2(card.hframes, card.vframes))
	card.set_instance_shader_parameter(&"kick", warp)
	var mount: float = 0.72 if h.archetype == &"sentry_turret" else 0.90
	if b.kick > 0.0:
		mount = RobotHitJolt.shipped().mount_of(h.archetype)
	card.set_instance_shader_parameter(&"mount", mount)
	card.set_instance_shader_parameter(&"stamp", 1.0 - smoothstep(1.0, 8.0, float(age)))
