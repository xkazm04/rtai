class_name StanceAmmo
extends RefCounted
## Weekend lab --stance-ammo: what a finisher gives Rivet's gun. `reload` = a full magazine at once;
## `only` = his guns also carry a finite reserve (stance.json ammo.reserve_mags spare magazines) and
## a finisher is the only thing that refills it. Off, or without --stance, guns are today's.

const RELOAD: StringName = &"reload"
const ONLY: StringName = &"only"

## Tests set it; &"" reads the launch flags.
static var mode: StringName = &""

## Every gun he has held, and the last one: a finisher lands with the claw out and the gun stowed.
var _guns: Array[GunHand] = []
var _gun: GunHand = null


static func now() -> StringName:
	if mode != &"":
		return mode
	return StringName(LaunchArgs.value("--stance-ammo")) if LaunchArgs.on("--stance") else &"off"


## The spare magazines a fresh gun starts with; Trigger.ENDLESS for today's guns.
static func start_reserve() -> int:
	return StanceTable.shipped().reserve_mags if now() == ONLY else Trigger.ENDLESS


func watch(arena: CombatArena) -> void:
	if arena.gun == null or arena.gun == _gun:
		return
	_gun = arena.gun
	if not _guns.has(_gun):
		_guns.append(_gun)


func feed() -> void:
	var m: StringName = now()
	if _gun == null or m not in [RELOAD, ONLY] or _gun.trigger.spec.magazine <= 0:
		return
	var t: Trigger = _gun.trigger
	t.ammo = t.spec.magazine
	t.reload_left = 0
	if m == ONLY:
		t.reserve = mini(t.reserve + 1, StanceTable.shipped().reserve_mags)


func write_state(out: StreamPeerBuffer) -> void:
	for g: GunHand in _guns:
		out.put_32(g.trigger.reserve)
