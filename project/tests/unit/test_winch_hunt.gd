extends GutTest
## n44 --turns-n44: the winch against a man who runs. Whoever runs across in front of it without a
## look is hooked and struck; whoever closes in is not led, and whoever reads the arm gets away.

const RUNS: Array[float] = [6.75, 9.3]  # Rivet's walk and his sprint
const PASSES: Array[float] = [3.5, 5.0, 6.5]  # metres off it as he runs past
const LEADS: Array[float] = [0.6, 1.0, 1.4]  # seconds of his run before he is level with it
## How he runs as the arm goes up, in degrees from straight at it: at, slanting in, past, slanting
## away, straight away; and how far off he is then.
const WAYS: Dictionary[float, float] = {
	0.0: 9.0,
	15.0: 7.0,
	22.0: 4.0,
	30.0: 5.0,
	37.0: 8.5,
	45.0: 8.0,
	90.0: 6.0,
	135.0: 4.0,
	180.0: 3.5
}
const ON_LINE_M: float = 0.9  # the hook's half width and his own
const ACCEL: float = 30.0
## Ticks from the arm's lock to a person's answer.
const REACTION: int = 15

var arena: CombatArena
var foe: Fighter
var row: NewFoeTable.Row = NewFoeTable.shipped().row(NewFoes.WINCH)
var now: int
var vel: Vector2


func after_each() -> void:
	LaunchArgs.parse()


func _open(on: bool, at: Vector2) -> void:
	LaunchArgs.parse(["--turns-n44=" + ("on" if on else "off")])
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.guard_map = GuardRouteMap.new(Rect2(-90, -90, 180, 180), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.guard = PlayerGuard.new()
	foe = arena.squad_ai.spawn_member(arena, Vector2.ZERO, NewFoes.WINCH)
	foe.pos = Vector2.ZERO
	arena.rivet.pos = at
	arena.rivet.hp = 1000.0
	vel = Vector2.ZERO
	now = 0


func _brain() -> WinchBrain:
	return NewFoes.brain_for(arena, foe) as WinchBrain


## Rivet runs at `want`, turning and stopping as fast as his legs let him.
func _tick(want: Vector2) -> void:
	now += 1
	vel = vel.move_toward(want, ACCEL * SimClock.TICK_DT)
	arena.rivet.pos += vel * SimClock.TICK_DT
	arena.guard.step(false, true)
	arena.step(now)


func _until(phase: int, want: Vector2, limit: int) -> bool:
	for i: int in limit:
		_tick(want)
		if _brain().phase == phase:
			return true
	return false


## A man runs past it, and what he does once he has read the arm. 1: caught, 0: missed, -1: it
## never threw.
func _thrown(on: bool, pass_m: float, lead_s: float, speed: float, answer: String) -> int:
	_open(on, Vector2(pass_m, -speed * lead_s))
	var run: Vector2 = Vector2(0, speed)
	vel = run
	if not _until(WinchBrain.P_WINDUP, run, 150):
		return -1
	var locks: int = _brain().until - row.ticks("lock_s") - _brain().lock_more
	while _brain().phase in [WinchBrain.P_WINDUP, WinchBrain.P_THROW]:
		var read: bool = now >= locks + REACTION
		var want: Vector2 = run
		if read and answer == "stop":
			want = Vector2.ZERO
		elif read and answer == "back":
			want = -run
		elif read and answer == "aside":
			want = run.orthogonal()
		elif answer == "roll" and _brain().hook_out:
			arena.rivet.exposed = _brain().hook_at.distance_to(arena.rivet.pos) > 2.5
		_tick(want)
	return int(_brain().phase == WinchBrain.P_REEL)


## The share of its throws at runners that catch one who gives `answer`.
func _share(on: bool, answer: String) -> float:
	var caught: int = 0
	var thrown: int = 0
	for pass_m: float in PASSES:
		for lead_s: float in LEADS:
			for speed: float in RUNS:
				var got: int = _thrown(on, pass_m, lead_s, speed, answer)
				thrown += int(got >= 0)
				caught += int(got == 1)
	gut.p("%s, %s: %d of %d" % ["on" if on else "off", answer, caught, thrown])
	assert_gt(thrown, 5, "it does throw")
	return float(caught) / maxi(thrown, 1)


func test_whoever_reads_the_arm_gets_away_and_whoever_closes_in_is_not_led() -> void:
	assert_eq(_share(true, "run on"), 0.0, "past him: he closes in as the arm locks")
	gut.p("aside, along the line for most of them: %.2f" % _share(true, "aside"))
	for answer: String in ["stop", "back", "roll"]:
		assert_lte(_share(true, answer), _share(false, answer) + 0.12, "%s is an answer" % answer)


## Of six who run across in front of it, from the moment the arm goes up and without a look.
func _crossing(on: bool) -> int:
	var caught: int = 0
	for off_m: float in [4.0, 5.5, 7.0]:
		for speed: float in RUNS:
			_open(on, Vector2(off_m, 0))
			assert_true(_until(WinchBrain.P_WINDUP, Vector2.ZERO, 600), "it throws")
			while _brain().phase in [WinchBrain.P_WINDUP, WinchBrain.P_THROW]:
				_tick(Vector2.UP * speed)
			caught += int(_brain().phase == WinchBrain.P_REEL)
	return caught


func test_it_leads_whoever_runs_across_in_front_of_it() -> void:
	assert_eq(_crossing(false), 0, "before: behind him")
	assert_gte(_crossing(true), 3, "now he runs into the hook")


## He sees the glint and steps ACROSS the line the arm points along: back off it on the side he is
## on, or, with the line already on him, over it the way he is moving. 1: caught, 0: missed.
func _stepped(on: bool, way: float, speed: float) -> int:
	_open(on, Vector2(WAYS[way], 0))
	assert_true(_until(WinchBrain.P_WINDUP, Vector2.ZERO, 600), "it throws")
	var want: Vector2 = Vector2.LEFT.rotated(deg_to_rad(way)) * speed
	var locks: int = _brain().until - row.ticks("lock_s") - _brain().lock_more
	var held: Vector2 = Vector2.ZERO
	while _brain().phase in [WinchBrain.P_WINDUP, WinchBrain.P_THROW]:
		if now == locks + 1:
			held = _brain().aim
		if now == locks + REACTION:
			var off: float = held.cross(arena.rivet.pos - foe.pos)
			var side: float = signf(off) if absf(off) > ON_LINE_M else signf(held.cross(vel))
			want = held.rotated(PI / 2.0) * (side if side != 0.0 else 1.0) * speed
		if on and now > locks and _brain().phase == WinchBrain.P_WINDUP:
			assert_almost_eq(_brain().aim, held, Vector2(0.001, 0.001), "locked is locked")
		_tick(want)
	return int(_brain().phase == WinchBrain.P_REEL)


func test_a_step_across_the_line_gets_him_out() -> void:
	var caught: Dictionary[bool, int] = {false: 0, true: 0}
	for way: float in WAYS:
		for speed: float in RUNS:
			for on: bool in caught:
				caught[on] += _stepped(on, way, speed)
	gut.p("across: %d of %d before, %d now" % [caught[false], WAYS.size() * 2, caught[true]])
	assert_eq(caught[true], 0, "whoever steps across is out")


## Rivet sprints off with the hook in him: seconds of sprint until he is hurt (-1: never).
func _hooked(on: bool, away: Vector2) -> int:
	_open(on, Vector2(6, 0))
	assert_true(_until(WinchBrain.P_REEL, Vector2.ZERO, 600), "hooked standing")
	var hp: float = arena.rivet.hp
	for i: int in 200:
		_tick(away)
		if arena.rivet.hp < hp:
			return i
	return -1


func test_a_hooked_man_no_longer_sprints_away_on_the_cable() -> void:
	assert_eq(_hooked(false, Vector2(9.3, 0)), -1, "before: faster than the reel, never struck")
	var foe_from: Vector2 = Vector2.ZERO
	var at: int = _hooked(true, Vector2(9.3, 0))
	assert_between(at, 20, row.ticks("reel_max_s"), "now the cable only gets shorter")
	assert_gt(foe.pos.x, foe_from.x + 0.5, "he drags the winch after him")
	assert_false(_brain().hook_out, "and the blow lets him go")


func test_the_cable_never_gets_longer_and_a_roll_or_a_hit_still_ends_it() -> void:
	for way: String in ["roll", "hit"]:
		_open(true, Vector2(6, 0))
		assert_true(_until(WinchBrain.P_REEL, Vector2.ZERO, 600), "hooked standing")
		assert_true(_until(WinchBrain.P_PUNCH, Vector2(9.3, 0), 120), "drawn in to the fist")
		assert_true(_brain().latched, "held until it lands")
		var hp: float = arena.rivet.hp
		if way == "roll":
			arena.rivet.exposed = false
		else:
			arena.hit_dir = Vector2.LEFT
			arena.damage(foe, 0.5, arena.rivet.id, &"pistol", &"shot")
		_tick(Vector2(9.3, 0))
		assert_false(_brain().latched, way)
		for i: int in row.ticks("haul_tell_s") + 2:
			_tick(Vector2(9.3, 0))
		assert_eq(arena.rivet.hp, hp, "%s: no blow" % way)


func test_no_throw_at_a_man_it_cannot_reach() -> void:
	_open(true, Vector2(5.0, 0))
	_tick(Vector2.ZERO)
	_brain().cooldown_until = 30
	for i: int in 240:
		_tick(Vector2(6.75, 0) if arena.rivet.pos.x < 60.0 else Vector2.ZERO)
		assert_ne(_brain().phase, WinchBrain.P_THROW, "he is running out of reach")
	assert_gt(foe.pos.x, 1.0, "it comes after him instead")


func test_a_man_who_stands_just_past_its_fist_is_walked_up_to_and_struck() -> void:
	for on: bool in [false, true]:
		_open(on, Vector2(2.4, 0))
		_tick(Vector2.ZERO)
		_brain().cooldown_until = 100000  # no hook: the fist alone
		var hp: float = arena.rivet.hp
		var low: float = hp  # he mends again before the count is over
		for i: int in 300:
			_tick(Vector2.ZERO)
			low = minf(low, arena.rivet.hp)
		assert_eq(low < hp, on, "punches the air before, lands now")
