extends GutTest
## n39 foes: what the person-like bot can see of a new kind's attack (FoeReaderCue): nothing
## before the lock, one cue per attack from the lock to the blow, a canister only once it flies.

var arena: CombatArena
var now: int


func after_each() -> void:
	LaunchArgs.parse()


func _open(id: StringName, dist: float) -> Fighter:
	LaunchArgs.parse(["--new-foes=on"])
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.guard = PlayerGuard.new()
	var foe: Fighter = arena.squad_ai.spawn_member(arena, Vector2.ZERO, id)
	foe.pos = Vector2.ZERO
	arena.rivet.pos = Vector2(dist, 0)
	arena.rivet.hp = 100000.0
	now = 0
	return foe


func _tick() -> void:
	now += 1
	arena.guard.step(false, true)
	arena.step(now)


## Steps until `foe` shows a cue of `kind` (null after `limit` ticks); `seen` gets every key.
func _until(foe: Fighter, kind: int, seen: Dictionary[String, bool], limit: int) -> FoeReaderCue:
	for i: int in limit:
		_tick()
		var cue: FoeReaderCue = FoeReaderCue.of(NewFoes.brain_for(arena, foe), foe, now)
		if cue != null:
			seen[cue.key] = true
			if cue.kind == kind:
				return cue
	return null


func test_a_leap_shows_nothing_before_the_lock_and_one_cue_from_the_lock_to_the_blow() -> void:
	var foe: Fighter = _open(NewFoes.POUNCER, 6.0)
	var seen: Dictionary[String, bool] = {}
	var cue: FoeReaderCue = _until(foe, FoeReaderCue.LINE, seen, 200)
	assert_not_null(cue, "the lock shows")
	var brain: PouncerBrain = NewFoes.brain_for(arena, foe) as PouncerBrain
	assert_eq(brain.phase, PouncerBrain.P_CROUCH, "while it is still folded")
	assert_lte(brain.until - now, brain.row.ticks("lock_s"), "and not before the aim is locked")
	assert_gt(cue.blow_at, now, "the blow is still to come")
	var hp: float = arena.rivet.hp
	for i: int in 60:
		_tick()
		var next: FoeReaderCue = FoeReaderCue.of(brain, foe, now)
		if next != null:
			seen[next.key] = true
		if arena.rivet.hp < hp:
			break
	assert_lt(arena.rivet.hp, hp, "the leap lands on a Rivet who stands")
	assert_eq(seen.size(), 1, "one attack, one cue to react to: %s" % [seen.keys()])
	assert_lte(
		absi(now - cue.blow_at),
		4,
		"and the blow came when the cue said (off by %d)" % (now - cue.blow_at)
	)


func test_a_canister_is_a_cue_once_it_flies_with_the_spot_it_will_land_on() -> void:
	var foe: Fighter = _open(NewFoes.LOBBER, 8.0)
	var seen: Dictionary[String, bool] = {}
	var cue: FoeReaderCue = _until(foe, FoeReaderCue.SHELL, seen, 300)
	assert_not_null(cue, "the canister flies")
	assert_eq(seen.size(), 1, "the wind-up itself was no cue")
	assert_lt(cue.spot.distance_to(arena.rivet.pos), 1.0, "it names the landing spot")
	assert_gt(cue.blow_at, now)


func test_a_close_blow_and_a_reel_are_cues_of_their_own() -> void:
	var foe: Fighter = _open(NewFoes.WINCH, 7.0)
	var seen: Dictionary[String, bool] = {}
	assert_not_null(_until(foe, FoeReaderCue.LINE, seen, 200), "the hook's lock")
	assert_not_null(_until(foe, FoeReaderCue.REEL, seen, 120), "the hook bit")
	assert_not_null(_until(foe, FoeReaderCue.CLOSE, seen, 200), "the punch winds up")
	assert_eq(seen.size(), 3, "three things to react to: %s" % [seen.keys()])
