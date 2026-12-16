class_name RigFeed
extends RefCounted
## What a host (the city sim's people, the player, a test) hands CharacterRigs each tick: one row
## per person in parallel packed arrays (no per-actor objects, GDS-09). Positions are world px
## (32 px = 1 m on foot). A clip column starts an authored clip on that row this tick.
## look = a RigVariant.crowd() index, or LOOK_AUTO for a stable pick from the actor id.

## DOWN: knocked down by a tackle (features/bodies): lying, gets up when the flag clears.
enum Flag { DEAD = 1, AIMING = 2, GUN_OUT = 4, FLEE = 8, DOWN = 16, AIM_TELL = 32, CONTACT = 64 }

const LOOK_AUTO: int = 255

var count: int = 0
var ids: PackedInt32Array = PackedInt32Array()
var kinds: PackedByteArray = PackedByteArray()
var looks: PackedByteArray = PackedByteArray()
var pos: PackedVector2Array = PackedVector2Array()
var vel: PackedVector2Array = PackedVector2Array()
var face: PackedFloat32Array = PackedFloat32Array()
var aim: PackedVector2Array = PackedVector2Array()
var flags: PackedByteArray = PackedByteArray()
var clip: PackedByteArray = PackedByteArray()
var clip_arg: PackedFloat32Array = PackedFloat32Array()
var _steps: FoeHandoff


func _init(capacity: int = 0) -> void:
	reserve(capacity)


func contacts(i: int) -> FoeHandoff:
	if not has_flag(i, Flag.CONTACT):
		return null
	if _steps == null:
		_steps = FoeHandoff.new()
	return _steps


func reserve(capacity: int) -> void:
	@warning_ignore_start("return_value_discarded")
	ids.resize(capacity)
	kinds.resize(capacity)
	looks.resize(capacity)
	pos.resize(capacity)
	vel.resize(capacity)
	face.resize(capacity)
	aim.resize(capacity)
	flags.resize(capacity)
	clip.resize(capacity)
	clip_arg.resize(capacity)
	@warning_ignore_restore("return_value_discarded")
	count = mini(count, capacity)


## Overwrites row i (grows the arrays when needed); returns i.
func put(i: int, id: int, kind: BodyPlan.Kind, at: Vector2, velocity: Vector2) -> int:
	if i == 0 and _steps != null:
		_steps.begin()
	if i >= ids.size():
		reserve(maxi(i + 1, ids.size() * 2))
	ids[i] = id
	kinds[i] = kind
	looks[i] = LOOK_AUTO
	pos[i] = at
	vel[i] = velocity
	face[i] = velocity.angle() if velocity.length_squared() > 1.0 else 0.0
	aim[i] = at
	flags[i] = 0
	clip[i] = RigClips.Clip.NONE
	clip_arg[i] = 0.0
	count = maxi(count, i + 1)
	return i


## Takes the columns CitySim.fill_feed_rows built, in its order, then the row count; the columns
## replace this feed's (one spare row after `count`, so the next put does not grow them).
func adopt_rows(rows: Array) -> void:
	ids = rows[0]
	kinds = rows[1]
	looks = rows[2]
	pos = rows[3]
	vel = rows[4]
	face = rows[5]
	aim = rows[6]
	flags = rows[7]
	clip = rows[8]
	clip_arg = rows[9]
	count = rows[10]


func has_flag(i: int, f: Flag) -> bool:
	return (flags[i] & f) != 0


func look_of(i: int) -> int:
	if looks[i] != LOOK_AUTO:
		return looks[i]
	return RigVariant.crowd_index_for(ids[i], kinds[i] as BodyPlan.Kind)
