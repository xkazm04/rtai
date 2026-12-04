class_name OverclockGroundView
extends Node2D
## Rivet's heat on the street from Overclock level 3: a banded glow under him, molten footprints
## behind him while he moves, and warm light on his plates. World px, under the bodies. View only.

const AMBER: Color = PlayerGuardView.AMBER
const SOOT: Color = Color("#2a2022")
const PRINT_TICKS: int = 70
const STRIDE_M: float = 0.55
const FOOT_M: float = 0.17
const WARM: Color = Color(1.3, 1.02, 0.72)
const COLD: Color = Color.WHITE

var _clock: Overclock
var _arena: CombatArena
var _rigs: CharacterRigs
var _heat: float = 0.0
var _at: Vector2 = Vector2.ZERO
var _side: float = 1.0
var _last: Vector2 = Vector2.INF
## Each print: x, y (metres) and the tick it was pressed.
var _prints: Array[Vector3] = []


static func attach(layer: CanvasLayer, arena: CombatArena, rigs: CharacterRigs) -> void:
	var clock: Overclock = Overclock.of(arena)
	if clock == null:
		return
	var v: OverclockGroundView = OverclockGroundView.new()
	v._clock = clock
	v._arena = arena
	v._rigs = rigs
	v.z_index = rigs.z_index - 1
	v.process_priority = 12
	layer.add_child(v)


func _process(_delta: float) -> void:
	var goal: float = 0.0
	if _arena.rivet.alive() and _clock.level() >= OverclockHeatView.HOT_LEVEL:
		goal = 0.65 if _clock.level() == OverclockHeatView.HOT_LEVEL else 1.0
	var was: float = _heat
	_heat = move_toward(_heat, goal, 0.04)
	_press()
	var rig: CutRig = _rigs.rig_for(_arena.rivet.id)
	_at = to_local(rig.global_position) if rig != null else _arena.rivet.pos * SimConst.PX_PER_M
	if rig != null and (_heat > 0.0 or was > 0.0):  # cold: other looks own the tint
		rig.modulate = COLD.lerp(WARM, _heat * (0.8 + 0.2 * sin(_arena.tick * 0.12)))
	queue_redraw()


func _press() -> void:
	var at: Vector2 = _arena.rivet.pos
	while not _prints.is_empty() and _arena.tick - _prints[0].z > PRINT_TICKS:
		_prints.remove_at(0)
	if not _last.is_finite():
		_last = at
	var step: Vector2 = at - _last
	if step.length() < STRIDE_M:
		return
	_last = at
	if _heat > 0.0 and step.length() < 3.0:
		_side = -_side
		var foot: Vector2 = at + step.normalized().orthogonal() * _side * FOOT_M
		_prints.append(Vector3(foot.x, foot.y, _arena.tick))


func _draw() -> void:
	var unit: float = SimConst.PX_PER_M
	for p: Vector3 in _prints:
		var age: float = (_arena.tick - p.z) / PRINT_TICKS
		var tint: Color = AMBER.lerp(SOOT, minf(age * 1.6, 1.0))
		draw_circle(Vector2(p.x, p.y) * unit, 0.15 * unit, Color(tint, 1.0 - age * age))
	if _heat <= 0.0:
		return
	var pulse: float = 1.0 + 0.06 * sin(_arena.tick * 0.12)
	for ring: int in 3:
		var r: float = (0.95 - 0.25 * ring) * unit * pulse * (0.6 + 0.4 * _heat)
		draw_circle(_at, r, Color(AMBER, 0.16 * _heat))
