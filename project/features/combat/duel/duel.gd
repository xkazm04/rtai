class_name Duel
extends RefCounted
## Weekend lab 2026-12-05: the one object CombatArena asks about the duel experiments (stance and
## parry, the overclock meter). It is null with every flag off, so nothing is stepped or hashed.
## Beats are the only link between the two: whoever sees one calls beat(), Overclock scores it.

## Rivet turned a blow aside at `at`, back along `back` (view only).
signal parried(at: Vector2, back: Vector2)

const PARRY: StringName = &"parry"
const STANCE_BREAK: StringName = &"stance_break"
const FINISH: StringName = &"finish"
## Rivet landed a hit that cost hp (KILL follows when it killed).
const HIT: StringName = &"hit"
const KILL: StringName = &"kill"
const HURT: StringName = &"hurt"

## Null unless --stance=on.
var stance: StanceBook = null
## Null unless --overclock=on.
var clock: Overclock = null
## n44: the dead men in Rivet's claw or in the air, oldest first.
var thrown: Array[ClawThrow] = []
## An enrolled opponent can turn a contact before damage is applied.
var brace: Callable


static func from_flags() -> Duel:
	return make(LaunchArgs.on("--stance"), LaunchArgs.on("--overclock"))


static func make(with_stance: bool, with_clock: bool) -> Duel:
	if not with_stance and not with_clock:
		return null
	var d: Duel = Duel.new()
	d.stance = StanceBook.new() if with_stance else null
	d.clock = Overclock.new() if with_clock else null
	return d


func step(arena: CombatArena) -> void:
	if stance != null:
		stance.step()
	ClawThrow.step_all(arena, thrown)
	if clock != null:
		clock.step(arena)


## Before the guard: true when Rivet parried this blow (it deals nothing).
func parries(
	arena: CombatArena, victim: Fighter, killer_id: int, weapon: StringName, kind: StringName
) -> bool:
	if brace.is_valid() and brace.call(victim.id):
		return true
	if stance == null or victim != arena.rivet or kind != &"melee":
		return false
	if not DuelParry.takes(arena, killer_id, weapon):
		return false
	var at: Vector2 = victim.pos + victim.facing * victim.radius_m
	parried.emit(RivetBeatPose.clash_at(victim, at), victim.facing)  # n39: at arm's length
	beat(arena, PARRY)
	return true


## After hp changed: `took` is the hp the hit really cost. Only Rivet's own hits score.
func after_hit(
	arena: CombatArena, victim: Fighter, took: float, weapon: StringName, killer_id: int
) -> void:
	if victim == arena.rivet:
		if took > 0.0:
			beat(arena, HURT, took)
		return
	if stance != null and not victim.alive():
		stance.forget(victim.id)
	if killer_id != arena.rivet.id:
		return
	if took > 0.0:
		beat(arena, HIT, took)
	if stance != null and victim.alive():
		DuelParry.struck(arena, stance, victim, weapon)
	if took > 0.0 and not victim.alive():
		beat(arena, KILL)


## `amount` is the hp Rivet lost for HURT or took for HIT, else 0.
func beat(arena: CombatArena, id: StringName, amount: float = 0.0) -> void:
	if clock != null:
		clock.report(arena, id, amount)


func write_state(out: StreamPeerBuffer) -> void:
	if stance != null:
		stance.write_state(out)
	for t: ClawThrow in thrown:
		t.write_state(out)
	if clock != null:
		clock.write_state(out)
