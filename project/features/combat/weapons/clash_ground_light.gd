class_name ClashGroundLight
extends Node
## n39 gfx round 2 (--look-n39): an earned contact lights the ground it happens on. The impact
## lane's layer (ImpactFx, --impact) draws a flare on the bodies for a perfect parry, a
## counter-strike, a stance break, a finisher; this listens to the same signal
## (ClashWatch.clashed) and starts one `clash_pool` light there: a three-band paper disc printed
## into the floor under both fighters for a sixth of a second (GroundLight). It spends from the
## combat lights' own photosensitivity budget (FlashBudget.spend_light), so a flare that comes
## inside a second of a muzzle light stays dark on the ground. A child of ArenaCombatLights;
## without the look or without the impact layer it does nothing. Render only.

const KIND: StringName = &"clash_pool"
const BASE: StringName = &"muzzle_flash"
const RADIUS_M: float = 3.0
const LIFE_TICKS: int = 10
const STEPS: int = 3
## Frames between looks for the impact layer while it is not mounted yet.
const FIND_EVERY: int = 30

var host: ArenaCombatLights = null
var started: int = 0
var _watch: ClashWatch = null
var _frames: int = 0


## Made under `combat` (it lends its arena, lights and budget); null when the look is off.
static func attach(combat: ArenaCombatLights) -> ClashGroundLight:
	if not LookN39.on() or combat == null or combat.lights == null:
		return null
	if not combat.lights.kinds.has(BASE):
		return null
	var row: Dictionary = combat.lights.kinds[BASE].duplicate()
	row["radius_m"] = RADIUS_M
	row["life_ticks"] = LIFE_TICKS
	row["steps"] = STEPS
	row["cone_deg"] = 0.0
	combat.lights.kinds[KIND] = row
	var c: ClashGroundLight = ClashGroundLight.new()
	c.host = combat
	combat.add_child(c)
	return c


func _process(_delta: float) -> void:
	if _watch != null:
		return
	_frames += 1
	if _frames % FIND_EVERY == 1:
		var fx: ImpactFx = get_tree().root.find_child(ImpactFx.NODE, true, false) as ImpactFx
		if fx != null and fx.arena == host.arena:
			listen(fx.watch)


## Starts a pool on every contact `watch` names from now on.
func listen(watch: ClashWatch) -> void:
	_watch = watch
	@warning_ignore("return_value_discarded")
	watch.clashed.connect(_on_clash)


func _on_clash(_kind: StringName, at: Vector2, _dir: Vector2) -> void:
	if not host.on or host.reduced_motion or not host.budget.spend_light():
		return
	if host.lights.add(KIND, at * SimConst.PX_PER_M, 0.0, host.arena.tick) >= 0:
		started += 1
