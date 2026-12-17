class_name SilentOrders06
extends RefCounted
## Two points per activation. A partly spent movement point can be split
## between destinations, but a shot needs a full point in reserve.
const STEP := 4.2
const DASH_FACTOR := 1.64
const PHASE := 98
const MAX_HP := 7
const CLIP := 2

var turn: int = 1
var available: float = STEP * 2.
var patrol: int = 0
var overwatch: bool = false
var retaliated: bool = false
var hp: int = MAX_HP
var rounds: int = CLIP
var shot := SilentShot06.new()
var shots: int = 0
var strikes: int = 0
var counters: int = 0
var received: int = 0
var saves: int = 0
var victims: int = 0
var waits: int = 0
var braces: int = 0


func arrive() -> void:
	rounds = CLIP
	available = STEP * 2.
	patrol = 0
	overwatch = false
	shot = SilentShot06.new()


func busy() -> bool:
	return patrol > 0 or shot.active()


func can_act() -> bool:
	return not busy() and available + .001 >= STEP


func pace(quick: bool) -> float:
	return DASH_FACTOR if quick else 1.


func walk(length: float, quick: bool) -> void:
	available = maxf(0., available - length / pace(quick))
	if available < .01:
		available = 0.


func spend() -> void:
	walk(STEP, false)


func finish_turn() -> void:
	available = 0.
	patrol = PHASE
	retaliated = false


func opening(s: SilentRun06, cmd: SilentIntent06) -> bool:
	if cmd.fire and can_act():
		var victim: int = cmd.aim if cmd.aim >= 0 else shot.nearest(s)
		if shot.viable(s, victim):
			spend()
			shot.launch(s, victim)
			return true
	if cmd.ambush and can_act() and rounds > 0:
		overwatch = true
		braces += 1
		s.sound = &"ui_confirm"
	elif cmd.end_turn:
		waits += 1
	else:
		return false
	s.runner.cancel()
	finish_turn()
	return true


func advance(s: SilentRun06) -> void:
	if shot.active():
		shot.advance(s)
		return
	if patrol == 0:
		if available <= 0.:
			finish_turn()
		return
	if overwatch and rounds > 0:
		var mark: int = shot.nearest(s)
		if mark >= 0:
			shot.launch(s, mark)
			counters += 1
			overwatch = false
			return
	var danger: int = _threat(s)
	if danger >= 0:
		retaliated = true
		shot.launch(s, danger, true)
		return
	patrol -= 1
	if patrol == 0:
		turn += 1
		available = STEP * 2.
		overwatch = false
		for g: SilentWarden06 in s.watch.guards:
			g.pace = 0.


func _threat(s: SilentRun06) -> int:
	if retaliated or patrol > PHASE - 24 or s.watch.disabled > 0:
		return -1
	for i: int in s.watch.guards.size():
		var g: SilentWarden06 = s.watch.guards[i]
		if not g.scrapped and g.sees and g.certainty >= .33 and g.visible_from(s.roof, s.runner.at):
			return i
	return -1


func report() -> Dictionary:
	return {
		"turns": turn,
		"hp": hp,
		"shoot": shots,
		"strikes": strikes,
		"downs": victims,
		"watches": braces,
		"overwatch_hits": counters,
		"return_fire": received,
		"cover_saves": saves,
		"passed": waits
	}
