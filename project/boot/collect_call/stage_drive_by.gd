class_name StageDriveBy
extends RefCounted
## Drive-by from the driver's window (w07 VC-11, `--drive-by=on`, owner Call 8 b): seated Rivet's
## fire press shoots his carried one-hand gun (held_classes.json kind one_hand) from the window on
## the side he aims at (car centre + 1.1 m across the car, outside its own hull so his round never
## starts in his own car), the aim bent by up to drive_by.spread_deg (a fixed pattern by tick, no
## RNG) and the gun's cadence stretched by 1 / drive_by.rate_k. Two-hand, shoulder and heavy guns
## refuse (06 shows the hint). Off: a seated fire press does nothing (the seat's before).

const FLAG: String = "--drive-by"
const WINDOW_M: float = 1.1
const HELD: String = "res://data/tables/held_classes.json"
const SPREAD_PATTERN: Array[float] = [0.0, 0.7, -0.5, 1.0, -1.0, 0.3, -0.8, 0.5]

## Tests: &"on" / &"off" overrides the flag; &"" reads it.
static var mode: StringName = &""
static var _one_hand: Dictionary[StringName, bool] = {}


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## The pilot's fire target while seated: kept for a drive-by, else dropped.
static func seated_aim(at: Vector2) -> Vector2:
	return at if on() else Vector2.INF


static func one_hand(weapon: StringName) -> bool:
	if _one_hand.is_empty():
		var t: DataTable = DataTable.open(HELD, "gtai.held-classes/1")
		var classes: Dictionary = t.object(t.raw, "classes")
		for id: String in classes:
			var row: Dictionary = classes[id]
			if str(row.get("kind", "")) == "one_hand":
				for w: Variant in row.get("weapons", []):
					_one_hand[StringName(str(w))] = true
	return _one_hand.has(weapon)


## The stage's fire this tick: on foot the arena's own; seated, the window shot or nothing.
static func fire(stage: CollectCallStage) -> bool:
	var arena: CombatArena = stage.arena
	var at: Vector2 = stage.intent.fire_at
	var car: VehicleBody = stage.vehicles.driving if stage.vehicles != null else null
	if car == null:
		return arena.rivet_fire(at)
	var weapon: StringName = arena.gun.trigger.spec.id if arena.gun != null else arena.rivet.weapon
	if not on() or not one_hand(weapon):
		return false
	var r: VehicleCombatRules = VehicleCombatRules.shipped()
	var right: Vector2 = car.head.orthogonal()
	var side: float = 1.0 if (at - car.pos).dot(right) >= 0.0 else -1.0
	var window: Vector2 = car.pos + right * side * WINDOW_M
	var spread: float = deg_to_rad(r.num(r.drive_by, "spread_deg", 4.0))
	var bend: float = SPREAD_PATTERN[posmod(stage.tick, SPREAD_PATTERN.size())] * spread
	var aim: Vector2 = window + (at - window).rotated(bend)
	var seat: Vector2 = arena.rivet.pos
	arena.rivet.pos = window
	var fired: bool = arena.rivet_fire(aim)
	arena.rivet.pos = seat
	if fired:
		_stretch(arena, r.num(r.drive_by, "rate_k", 0.75))
	return fired


## The gun's next shot waits 1 / rate_k as long.
static func _stretch(arena: CombatArena, rate_k: float) -> void:
	if arena.gun != null:
		arena.gun.trigger.cooldown = ceili(arena.gun.trigger.cooldown / maxf(rate_k, 0.1))
	else:
		arena.rivet.cooldown = ceili(arena.rivet.cooldown / maxf(rate_k, 0.1))
