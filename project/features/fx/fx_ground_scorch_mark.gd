class_name FxGroundScorchMark
extends Node2D
## d40 frames: one held fire scorch of FxGroundScorch. FightScorch.draw prints a mark at a strength
## that moves only in its last FADE_TICKS, so it is redrawn only when that strength changes.

## Prints drawn (tests).
var prints: int = 0
var _m: Vector4
var _k: float = -1.0


func _init(m: Vector4) -> void:
	_m = m
	use_parent_material = true


## FightScorch.draw's strength at `tick` (START_K at full, to 0 over FADE_TICKS).
static func strength(m: Vector4, tick: int) -> float:
	var left: int = FightScorch.HOLD_TICKS + FightScorch.FADE_TICKS - (tick - int(m.w))
	return FightScorch.START_K * clampf(float(left) / float(FightScorch.FADE_TICKS), 0.0, 1.0)


func at_tick(tick: int) -> void:
	var k: float = strength(_m, tick)
	if k != _k:
		_k = k
		queue_redraw()


func _draw() -> void:
	prints += 1
	FightScorchArt.blotch(self, Vector2(_m.x, _m.y), _m.z, _k)
