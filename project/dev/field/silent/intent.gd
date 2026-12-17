class_name SilentIntent06
extends RefCounted
## One fixed-tick decision. Direct movement cancels an outstanding order.
var move := Vector2.ZERO
var walk_to := Vector2.INF
var request: int = -1
var use: bool = false
var quick: bool = false
var ping: bool = false
var lure_at := Vector2.INF
var stop: bool = false
var survey: bool = false
var end_turn: bool = false
var fire: bool = false
var aim: int = -1
var ambush: bool = false
