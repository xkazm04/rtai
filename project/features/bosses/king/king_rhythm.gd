class_name KingRhythm
extends RefCounted
## n37: the King's fight on foot has a rhythm (--boss-brain; king.json `rhythm`). Before, every
## recovery chained straight into the next blow or waited one flat gap, so the duel was an even
## stream: jab, jab, slam, again. Now a burst is at most `string_max` blows; after it he takes
## a breath of `breath_s` (he backs off to `breath_keep_m` and circles: the showman lets it sink
## in), then comes again. He does not breathe while Rivet is hurt under `press_hp`: then he
## presses. A breath is a longer gap, not a hold: an opening (a broken guard, a whiff) or a
## trigger of Rivet's hands is still answered at once. Sim state: hashed by KingMoves.
## n38 gap 4: with `landed_free` a blow that lands does not count toward the burst: a Rivet who
## neither blocks, parries nor dodges is pressed on without a breath; one who defends gets them.

var string_max: int = 0
var breath: int = 0
var breath_keep_m: float = 0.0
var breath_mps: float = 0.0
var press_hp: float = 0.0
var landed_free: bool = false
## Blows in the string so far, and the ticks of breath left.
var string: int = 0
var left: int = 0
var breaths: int = 0


func _init(cfg: Dictionary = {}) -> void:
	set_from(cfg)


## A phase's own numbers (king.json phases.<id>.rhythm) laid over what is set.
func set_from(cfg: Dictionary) -> void:
	string_max = roundi(BossAttack.opt(cfg, "string_max", float(string_max)))
	breath = BossAttack.ticks(BossAttack.opt(cfg, "breath_s", float(breath) * SimClock.TICK_DT))
	breath_keep_m = BossAttack.opt(cfg, "breath_keep_m", breath_keep_m)
	breath_mps = BossAttack.opt(cfg, "breath_mps", breath_mps)
	press_hp = BossAttack.opt(cfg, "press_hp", press_hp)
	landed_free = cfg.get("landed_free", landed_free) == true


func on() -> bool:
	return string_max > 0 and breath > 0


## A tell began: one more blow of this burst (chained or not: a burst is what he throws between
## two breaths).
func blow() -> void:
	string += 1
	left = 0


## n38: the blow just ended landed (KingWits): it gives back its place in the burst.
func landed() -> void:
	if landed_free:
		string = maxi(string - 1, 0)


## His first free tick after a blow. True when the string ends here: no chain, and a breath
## unless he presses (`pressing`: Rivet is hurt).
func ends(pressing: bool) -> bool:
	if not on() or string < string_max:
		return false
	string = 0
	if not pressing:
		left = breath
		breaths += 1
	return true


## One idle tick; true while he breathes.
func breathing() -> bool:
	if left <= 0:
		return false
	left -= 1
	return true


## The way he wants to go in a breath (a unit-or-shorter vector): back from Rivet (`to` points at
## him, `dist` m away) until his breathing distance, always circling to `side`.
func step_dir(to: Vector2, dist: float, side: float) -> Vector2:
	var back: Vector2 = -to if dist < breath_keep_m else Vector2.ZERO
	return (back + to.orthogonal() * side * 0.6).limit_length(1.0)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(string)
	out.put_32(left)
