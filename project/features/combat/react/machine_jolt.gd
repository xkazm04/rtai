class_name MachineJolt
extends RefCounted
## n33 03u-a: a robot's whole-sprite card keeps its own drawing through a hit and flinches as a
## body instead: a tilt away from the blow and a push along it, rising in RISE_TICKS and easing
## back to nothing by TICKS. View only and on by default. --machine-jolt=off uses the hit cell.
const FLAG: String = "--machine-jolt"
const TICKS: int = 14
const RISE_TICKS: int = 2
const LIGHT: StringName = &"light"
const HEAVY: StringName = &"heavy"
const BLAST: StringName = &"blast"
const TILT_DEG: Dictionary[StringName, float] = {LIGHT: 9.0, HEAVY: 14.0, BLAST: 18.0}
const PUSH_M: Dictionary[StringName, float] = {LIGHT: 0.08, HEAVY: 0.14, BLAST: 0.20}
## Unknown weapon or damage without a wound event: hp is measured in nail hits.
const HEAVY_FROM_HP: float = 1.5
const BLAST_FROM_HP: float = 3.0

## Tests: 1 forces on, 0 forces off, -1 reads the launch flag.
static var forced: int = -1
static var _weapons: WeaponTable


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	return LaunchArgs.value(FLAG) != "off"


static func class_of(hp_lost: float, weapon: StringName = &"") -> StringName:
	match weapon:
		&"claw":
			return LIGHT
		&"chainsaw", &"katana", &"plasma_sword", &"shotgun":
			return HEAVY
	if weapon != &"":
		if _weapons == null:
			_weapons = WeaponTable.shipped()
		var spec: WeaponSpec = _weapons.weapons.get(weapon)
		if spec != null:
			match spec.hit_class:
				LIGHT, &"medium":
					return LIGHT
				HEAVY, BLAST:
					return spec.hit_class
	if hp_lost >= BLAST_FROM_HP:
		return BLAST
	return HEAVY if hp_lost >= HEAVY_FROM_HP else LIGHT


## 0 before the blow and from TICKS on; 1 at the peak (tick RISE_TICKS - 1); eased down between.
static func envelope(age: int) -> float:
	if age < 0 or age >= TICKS:
		return 0.0
	if age < RISE_TICKS:
		return float(age + 1) / float(RISE_TICKS)
	var u: float = float(age - (RISE_TICKS - 1)) / float(TICKS - (RISE_TICKS - 1))
	return 1.0 - u * u * (3.0 - 2.0 * u)


## Radians of lean at `age`: the top of the card goes the way the blow travels.
static func tilt(cls: StringName, blow: Vector2, age: int) -> float:
	var side: float = 1.0 if blow.x >= 0.0 else -1.0
	return side * deg_to_rad(TILT_DEG[cls] if TILT_DEG.has(cls) else 0.0) * envelope(age)


## Pixels the card slides along the blow at `age`.
static func push(cls: StringName, blow: Vector2, age: int, px_per_m: float) -> Vector2:
	return blow.normalized() * (PUSH_M[cls] if PUSH_M.has(cls) else 0.0) * px_per_m * envelope(age)


## wk03 CB-04 (--robot-jolt): `placed` jolted by a RobotHitJolt `gain` (kick / extent) instead of
## a class: robot_jolt.json's machine_tilt_deg / machine_push_m times the gain, same envelope.
static func jolted_gain(
	placed: Transform2D, at: Vector2, gain: float, blow: Vector2, age: int, px_per_m: float
) -> Transform2D:
	var j: RobotHitJolt = RobotHitJolt.shipped()
	var side: float = 1.0 if blow.x >= 0.0 else -1.0
	var lean: float = side * deg_to_rad(j.machine_tilt_deg * gain) * envelope(age)
	var slide: Vector2 = blow.normalized() * j.machine_push_m * gain * px_per_m * envelope(age)
	var about: Transform2D = Transform2D(lean, at) * Transform2D(0.0, -at)
	return Transform2D(0.0, slide) * about * placed


## `placed` turned about the ground point `at` and slid along the blow.
static func jolted(
	placed: Transform2D, at: Vector2, cls: StringName, blow: Vector2, age: int, px_per_m: float
) -> Transform2D:
	var about: Transform2D = Transform2D(tilt(cls, blow, age), at) * Transform2D(0.0, -at)
	return Transform2D(0.0, push(cls, blow, age, px_per_m)) * about * placed
