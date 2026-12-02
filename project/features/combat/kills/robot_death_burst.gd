class_name RobotDeathBurst
extends RobotDeathFx
## n35 deaths D1 `robot_blown` (blast) and `robot_torn` (rend), and D3's war machine finishes.
## The card copy is cut into its six drawn regions (GibCardCut: head, torso, arms, legs). Blast:
## a flash and every region thrown along the blast and out from the body on arcs, spinning, over
## a soot scorch, smoke rising off the wreck. Rend: the head and arms are torn off one by one
## with sparks and oil, the trunk slumps over a spreading oil pool. The war machine (wave boss)
## first shudders through internal pops (blast) or has its plates peeled by the bite (rend)
## before the big blow and the heavy fall. No red: oil is ink, fire amber.
## n36 routes R2: the chainsaw's fatality on the war machine (its signature_kills.json row) first
## holds the machine on the bar for the row's hit-stop + grind (`lead`, RobotDeathGrind across the
## chest), then the rend finish runs as before.
## n36 routes2 W1 (`--war-saw-pop`): after the plates, as the head tears off, the core blows out of
## the torn opening with the katana's flash, spark column, smoke and cream shock ring.

const TORN: PackedInt32Array = [0, 3, 2]
const TEAR_GAP: int = 6
const WAR_POPS: PackedInt32Array = [0, 8, 16]
const WAR_BLOW: int = 24
const WAR_PEEL: int = 8
const WAR_PLATES: int = 5
## W1: the core pop, this many ticks into the finish (the last plate is off, the head goes).
const POP_AT: int = WAR_PEEL * WAR_PLATES

## Per region: [holder, start position px, launch tick (-1 = stays on the trunk)].
var bits: Array[Node2D] = []
var starts: PackedVector2Array = PackedVector2Array()
var launch: PackedInt32Array = PackedInt32Array()
var flyer: Node2D = null
var blast: bool = true
## W1: the chainsaw fatality ends with the core pop.
var pop: bool = false


func build() -> void:
	blast = kind == &"robot_blown"
	if row != null:
		lead = row.hitstop_ticks + row.grind_ticks
	pop = row != null and war and not blast and RobotDeathType.war_saw_pop()
	flyer = Node2D.new()
	flyer.z_index = 1
	add_child(flyer)
	move_child(over, -1)
	var card: Sprite2D = _card()
	if card == null:
		_add_bit(body, 0, -1 if not blast else _blow())
		return
	pivot.remove_child(body)
	for kp: Array in GibCardCut.split(card, local_xf(card, body)):
		var k: int = kp[0]
		var piece: Node2D = kp[1]
		_add_bit(piece, k, _launch_of(k))
	body.free()
	body = Node2D.new()
	pivot.add_child(body)


func _card() -> Sprite2D:
	for n: Node in body.get_children():
		if n is Sprite2D and (n as Sprite2D).texture != null:
			return n as Sprite2D
	return null


func _blow() -> int:
	return WAR_BLOW if war else 0


## The tick region `k` leaves: blast all at the blow; rend tears head and arms one by one (the
## war machine's after its plates), trunk and legs stay.
func _launch_of(k: int) -> int:
	if blast:
		return _blow()
	var at: int = TORN.find(k)
	if at < 0:
		return -1
	return (WAR_PEEL * WAR_PLATES if war else 4) + at * TEAR_GAP


func _add_bit(node: Node2D, _k: int, tick: int) -> void:
	var holder: Node2D = Node2D.new()
	var xf: Transform2D = node.transform
	holder.position = xf.origin
	node.transform = Transform2D(xf.x, xf.y, Vector2.ZERO)
	holder.add_child(node)
	(flyer if tick >= 0 else pivot).add_child(holder)
	bits.append(holder)
	@warning_ignore("return_value_discarded")
	starts.append(xf.origin)
	@warning_ignore("return_value_discarded")
	launch.append(tick)


func pose(a: int) -> void:
	var shudder: float = 0.0
	if war and a < _blow() + (0 if blast else WAR_PEEL * WAR_PLATES) and not still:
		shudder = sin(a * 2.7) * 0.025 * ppm
	for i: int in bits.size():
		_pose_bit(i, a, shudder)
	if not blast:
		var t0: int = 4
		for t: int in launch:
			t0 = maxi(t0, t + 4)
		var k: float = ease_in(span(a, t0, t0 + (26 if war else 22)))
		lay(1.1 * k, lerpf(1.0, 0.7, k), 0.15 * k)
		pivot.position.x += shudder


func _pose_bit(i: int, a: int, shudder: float) -> void:
	var holder: Node2D = bits[i]
	var t0: int = launch[i]
	if t0 < 0:
		return
	var t: float = maxf(float(a - t0), 0.0) / 60.0
	var p: Vector3 = RobotDeathArt.ballistic(t, _v(i), _up(i), 1.6, _z0(i))
	holder.position = RobotDeathArt.at_px(Vector2(starts[i].x, 0.0), p, ppm)
	holder.position.x += shudder if a < t0 else 0.0
	var land: float = minf(t, RobotDeathArt.land_time(_up(i), _z0(i)))
	holder.rotation = (art.rnd(i + 70) - 0.5) * (16.0 if blast else 9.0) * land


## Region `i`'s ground launch speed (m/s): along the blow and out from the body's middle.
func _v(i: int) -> Vector2:
	var out: Vector2 = Vector2(starts[i].x, 0.0).normalized() if absf(starts[i].x) > 1.0 else dir
	var speed: float = (3.2 if blast else 1.5) * (1.6 if war else 1.0) * (0.7 + 0.6 * art.rnd(i))
	return (dir * 1.3 + out + Vector2(0.0, art.rnd(i + 30) - 0.5)).normalized() * speed


func _up(i: int) -> float:
	return (3.0 if blast else 2.2) * (0.7 + 0.6 * art.rnd(i + 50)) * (1.2 if war else 1.0)


func paint_under(a: int) -> void:
	var r_m: float = (0.9 if blast else 0.5) * (1.9 if war else 1.0)
	if blast and a >= _blow():
		var g: float = span(a, _blow(), _blow() + 6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, r_m * g * ppm, Color(RobotDeathArt.SOOT, 0.7))
		draw_circle(Vector2(0.2, 0.1) * ppm, r_m * 0.55 * g * ppm, Color(RobotDeathArt.INK, 0.6))
		draw_set_transform(Vector2.ZERO)
	elif not blast:
		art.pool(Vector2(side * 0.15 * ppm, 0.0), a - 4, r_m)
	for i: int in bits.size():
		if launch[i] >= 0 and a >= launch[i]:
			var foot: Vector2 = bits[i].position + Vector2(0.0, _z_px(i, a))
			draw_circle(foot, 0.14 * ppm, Color(RobotDeathArt.INK, 0.3))


func _z_px(i: int, a: int) -> float:
	var t: float = maxf(float(a - launch[i]), 0.0) / 60.0
	return RobotDeathArt.ballistic(t, Vector2.ZERO, _up(i), 1.0, _z0(i)).z * ppm


## Region `i`'s starting height (m): its drawn centre over the feet.
func _z0(i: int) -> float:
	return maxf(-starts[i].y, 0.0) / ppm


func paint_over(a: int) -> void:
	if a < 0:
		RobotDeathGrind.paint(self, a + lead, lead, on_body(0.32, -0.45), on_body(0.42, 0.6))
	if blast:
		RobotDeathBurstArt.blast(self, a)
	else:
		RobotDeathBurstArt.torn(self, a)
	if pop:
		RobotDeathBurstArt.core_pop(self, on_body(0.55, 0.1), a - POP_AT)


func blow_tick() -> int:
	return _blow()


## Rend: the torn opening on the trunk once the first part is off: a ragged ink gap with cut
## cables (cream) and a dull ember of the core inside.
func paint_marks(a: int) -> void:
	if blast or a < 4:
		return
	var c: Vector2 = on_body(0.55, 0.1)
	var r: float = (0.3 if war else 0.2) * ppm * span(a, 4, 12)
	var rag: PackedVector2Array = PackedVector2Array()
	for k: int in 10:
		var d: float = r * (0.7 + 0.5 * mark_art.rnd(k))
		@warning_ignore("return_value_discarded")
		rag.append(c + Vector2.RIGHT.rotated(TAU * k / 10.0) * Vector2(d, d * 0.8))
	KillPoly.fill(marks, rag, RobotDeathArt.INK)
	marks.draw_circle(c, r * 0.35, Color(RobotDeathArt.AMBER, 0.5 * (1.0 - span(a, 12, 90))))
	for k: int in 3:
		var from: Vector2 = c + Vector2((k - 1) * r * 0.4, -r * 0.3)
		var to: Vector2 = from + Vector2((mark_art.rnd(k + 20) - 0.5) * r, r * 0.9)
		marks.draw_line(from, to, RobotDeathArt.EDGE, maxf(1.0, 0.03 * ppm), true)
