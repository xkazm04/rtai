class_name OhmCircuitView
extends Node2D
## n39 ghosts, round 2: Ohm's drop shown before it lands, and the circuit to Rivet (OhmCircuit).
## Through his charge a thin teal dashed ring stands at the discharge's reach (he had no preview
## at all) and a trembling thread runs from Ohm through Rivet and as far again behind him, with
## small corner brackets on every body it will take: move, and the thread moves with Rivet. On the
## discharge the thread becomes a bolt for BOLT_TICKS with a burst on each body it took.
## Teal only (the souls' colour). View only; a child of GhostDeployView.

const TEAL: Color = HaulerLook.TEAL
const INK: Color = Color(0.09, 0.08, 0.07)
const BOLT_TICKS: int = 14
const KINK_M: float = 0.9

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _charging: bool = false
var _marked: Array[Fighter] = []


func _process(_delta: float) -> void:
	var ghost: GhostDeploy = host.stage.pilot.ghosts.deploy
	var circuit: OhmCircuit = ghost.dump.circuit
	var ohm: bool = ghost.phase == GhostDeploy.Phase.ACTIVE and ghost.form == OhmStage.GHOST
	_charging = ohm and ghost.dump.pending() and ghost.dump.dread.enabled
	_marked = OhmCircuit.on_line(ghost) if _charging else ([] as Array[Fighter])
	var age: int = host.stage.tick - circuit.last_tick
	visible = _charging or (circuit.last_tick >= 0 and age < BOLT_TICKS)
	if visible:
		queue_redraw()


## 1 on the discharge tick, 0 after BOLT_TICKS.
static func bolt_k(age: int) -> float:
	return clampf(1.0 - float(age) / BOLT_TICKS, 0.0, 1.0)


## A zigzag from `a` to `b` (px): one kink per KINK_M, each `swing` px off the line, re-rolled
## every `beat` ticks so it trembles without a random stream.
static func thread(a: Vector2, b: Vector2, swing: float, beat: int) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array([a])
	var n: int = maxi(2, int(a.distance_to(b) / (KINK_M * SimConst.PX_PER_M)))
	var side: Vector2 = a.direction_to(b).orthogonal()
	for i: int in range(1, n):
		var roll: float = sin(float(i) * 12.9898 + float(beat) * 78.233) * 43758.5453
		var off: float = (roll - floorf(roll)) * 2.0 - 1.0
		@warning_ignore("return_value_discarded")
		out.append(a.lerp(b, float(i) / n) + side * off * swing)
	@warning_ignore("return_value_discarded")
	out.append(b)
	return out


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	var ghost: GhostDeploy = host.stage.pilot.ghosts.deploy
	var tick: int = host.stage.tick
	if _charging:
		var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy[OhmStage.GHOST]
		var k: float = 1.0 - float(ghost.dump.ticks_left) / maxf(float(row.charge_ticks), 1.0)
		_reach(ghost.spot * ppm, row.radius_m * ppm, k)
		var beat: int = 0 if host.reduced_motion else tick / 2
		var far: Vector2 = OhmCircuit.far_end(ghost.spot, host.stage.arena.rivet.pos)
		var line: PackedVector2Array = thread(far * ppm, ghost.spot * ppm, 5.0, beat)
		draw_polyline(line, Color(INK, 0.4), 4.0, true)
		draw_polyline(line, Color(TEAL, 0.45 + 0.5 * k), 2.0, true)
		for foe: Fighter in _marked:
			_bracket(foe.pos * ppm, (foe.radius_m + 0.25) * ppm)
		return
	var circuit: OhmCircuit = ghost.dump.circuit
	var fade: float = bolt_k(tick - circuit.last_tick)
	var bolt: PackedVector2Array = thread(
		circuit.last_from * ppm, circuit.last_to * ppm, 9.0, tick / 2
	)
	draw_polyline(bolt, Color(INK, 0.5 * fade), 9.0 * fade + 2.0, true)
	draw_polyline(bolt, Color(TEAL, fade), 5.0 * fade + 1.0, true)
	draw_polyline(bolt, Color(1.0, 1.0, 1.0, fade * fade), 2.0, true)
	for at: Vector2 in circuit.last_at:
		draw_arc(at * ppm, (0.5 + 0.5 * (1.0 - fade)) * ppm, 0.0, TAU, 20, Color(TEAL, fade), 3.0)


## The discharge's reach: 40 short teal dashes that close up as the charge fills.
func _reach(c: Vector2, r: float, k: float) -> void:
	var span: float = TAU / 40.0
	for i: int in 40:
		var from: float = span * i
		var col: Color = Color(TEAL, 0.3 + 0.5 * k)
		draw_arc(c, r, from, from + span * (0.35 + 0.4 * k), 3, col, 2.0, true)


func _bracket(c: Vector2, r: float) -> void:
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var corner: Vector2 = c + Vector2(r * sx, r * sy)
			for leg: Vector2 in [Vector2(-r * 0.5 * sx, 0.0), Vector2(0.0, -r * 0.5 * sy)]:
				draw_line(corner, corner + leg, Color(INK, 0.6), 5.0, true)
				draw_line(corner, corner + leg, TEAL, 2.0, true)
