class_name LookRig
extends ServoRig
## Servo's own rig, drawn as ever, that also remembers where it drew the body and the pads this
## tick (metres on the floor, the stand's lift taken off). Dev only (ServoLook).

var body_at: Vector2 = Vector2.ZERO
var face: Vector2 = Vector2.RIGHT
var pads_at: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var drawn: int = 0


func _pads(o: Vector2, fwd: Vector2, low: int) -> void:
	body_at = o
	face = fwd
	drawn += 1
	super._pads(o, fwd, low)


## The arm runs to its pad: strut()'s second end is where the pad is drawn.
func strut(n: StringName, a: Vector2, b: Vector2, tint: Color, wk: float) -> void:
	if n == &"arm":
		var s: int = 0 if (a - body_at - up).dot(face.orthogonal()) < 0.0 else 1
		pads_at[s] = b - up * 0.5 - up1 / ServoArt.STAND_M * ServoStrike.lift(fight)
	super.strut(n, a, b, tint, wk)
