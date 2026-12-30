class_name KronkCultChain
extends RefCounted
## n45 (`--cult-walk-n45`, render only): the chain a cultist hauls over the ground, out from under
## his robe: each link follows the one before.

## A link's length on the ground (m) and how many trail.
const LINK_M: float = 0.36
const LINKS: int = 3

var _tail: Array[Vector2] = []


func step(pos: Vector2, facing: Vector2) -> void:
	var before: Vector2 = pos
	for i: int in LINKS:
		if _tail.size() <= i:
			_tail.append(before - facing * LINK_M)
		_tail[i] = before + (_tail[i] - before).normalized() * LINK_M
		before = _tail[i]


## Where each link goes, for a man standing at `pos` (m).
func links(pos: Vector2) -> Array[Transform2D]:
	var out: Array[Transform2D] = []
	var before: Vector2 = pos
	for at: Vector2 in _tail:
		var way: Vector2 = KronkCultFigure.screen(at - before)
		var long: Vector2 = Vector2(way.length() / LINK_M, 1.0)
		var turn: Transform2D = Transform2D(way.angle(), long, 0.0, Vector2.ZERO)
		out.append(KronkCultFigure.on(before) * turn)
		before = at
	return out
