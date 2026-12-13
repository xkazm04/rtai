class_name TonnagePinView
extends Node2D
## n39 ghosts, round 2: Tonnage's pin (TonnagePin) on the bodies themselves. Through his charge
## every body under the landing spot that the dump will not kill carries heavy teal corner
## brackets closing in on it (this one will be pinned). After the dump each pinned body wears a
## clamp for as long as it is held: two ink jaws with a teal edge pressed on it from both
## sides, opening as the hold runs out. View only; a child of GhostDeployView.

const TEAL: Color = HaulerLook.TEAL
const INK: Color = Color(0.09, 0.08, 0.07)

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _aimed: Array[Fighter] = []
var _charge_k: float = 0.0


func _process(_delta: float) -> void:
	var ghost: GhostDeploy = host.stage.pilot.ghosts.deploy
	var pin: TonnagePin = ghost.dump.pin
	_aimed.clear()
	var on: bool = ghost.phase == GhostDeploy.Phase.ACTIVE and ghost.form == HaulerStage.GHOST
	if on and ghost.dump.pending() and ghost.dump.dread.enabled:
		var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy[HaulerStage.GHOST]
		_charge_k = 1.0 - float(ghost.dump.ticks_left) / maxf(float(row.charge_ticks), 1.0)
		for foe: Fighter in TonnagePin.under(ghost, ghost.spot):
			if foe.hp > row.dump_damage:
				_aimed.append(foe)
	var held: bool = pin.last_tick >= 0 and held_k(host.stage.tick - pin.last_tick, _hold()) > 0.0
	visible = not _aimed.is_empty() or (held and not pin.last.is_empty())
	if visible:
		queue_redraw()


func _hold() -> int:
	return host.stage.pilot.ghosts.deploy.dump.dread.tuning.pin_hold_ticks


## 1 on the dump tick, 0 when the hold has run out.
static func held_k(age: int, hold_ticks: int) -> float:
	return clampf(1.0 - float(age) / maxf(float(hold_ticks), 1.0), 0.0, 1.0)


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	for foe: Fighter in _aimed:
		var r: float = (foe.radius_m + 0.9 - 0.55 * _charge_k) * ppm
		_bracket(foe.pos * ppm, r)
	var pin: TonnagePin = host.stage.pilot.ghosts.deploy.dump.pin
	var k: float = held_k(host.stage.tick - pin.last_tick, _hold())
	if pin.last_tick < 0 or k <= 0.0:
		return
	for foe: Fighter in pin.last:
		if foe.alive():
			_clamp(foe.pos * ppm, (foe.radius_m + 0.35) * ppm, k)


## Two jaws left and right of the body, `k` 1 = shut on it, 0 = open and gone.
func _clamp(c: Vector2, r: float, k: float) -> void:
	var gap: float = r * (1.05 + 0.8 * (1.0 - k))
	for side: float in [-1.0, 1.0]:
		var jaw: PackedVector2Array = PackedVector2Array()
		for i: int in 7:
			var a: float = (float(i) / 6.0 - 0.5) * 1.9
			var at: Vector2 = Vector2(cos(a) * side, sin(a)) * gap
			@warning_ignore("return_value_discarded")
			jaw.append(c + at)
		draw_polyline(jaw, Color(INK, 0.5 + 0.5 * k), 12.0, true)
		draw_polyline(jaw, Color(TEAL, 0.4 + 0.6 * k), 5.0, true)
		var bar: Vector2 = Vector2(side * gap, 0.0)
		draw_line(c + bar, c + bar * 1.45, Color(INK, 0.5 + 0.5 * k), 12.0, true)
		draw_line(c + bar, c + bar * 1.45, Color(TEAL, 0.4 + 0.6 * k), 5.0, true)


func _bracket(c: Vector2, r: float) -> void:
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var corner: Vector2 = c + Vector2(r * sx, r * sy)
			for leg: Vector2 in [Vector2(-r * 0.5 * sx, 0.0), Vector2(0.0, -r * 0.5 * sy)]:
				draw_line(corner, corner + leg, Color(INK, 0.6), 7.0, true)
				draw_line(corner, corner + leg, TEAL, 3.5, true)
