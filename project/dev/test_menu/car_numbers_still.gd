extends SceneTree
## 07 x 06 still (dev only, windowed): the range with --range-cars (car combat forced on); each
## parked car takes a car_damaged hit, then one PNG shows where the numbers sit against the hulls
## (the anchor check), in $GTAI_STILLS_OUT.

const KNOWN_FLAGS: PackedStringArray = []
const HIT_AT: int = 90
const SHOT_AT: int = 100

var _frame: int = 0


func _initialize() -> void:
	SettingsStore.shared().override(&"hud_damage_numbers", true)
	TestModeLaunch.choose(TestModeLaunch.RANGE, 1)
	TestModeLaunch.flags = TestModeLaunch.flags + PackedStringArray(["--range-cars"])
	@warning_ignore("return_value_discarded")
	change_scene_to_file(TestModeLaunch.RANGE)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == HIT_AT:
		_hit_cars()
	elif _frame == SHOT_AT:
		var out: String = OS.get_environment("GTAI_STILLS_OUT").path_join("car_numbers.png")
		var ok: bool = root.get_texture().get_image().save_png(out) == OK
		printerr("car numbers still: %s %s" % [ok, out])
		quit(0 if ok else 1)
	return false


## Every parked car as if a round hit it: CombatOverlays draws its number on the hull.
func _hit_cars() -> void:
	var session: Object = current_scene.get(&"session")
	var stage: Object = session.get(&"stage")
	var arena: Object = stage.get(&"arena")
	var svc: Object = stage.get(&"vehicles")
	var meta: StringName = &"w07_car_combat"  # ArenaCarCombat.META (not named: -s compile order)
	var combat: Object = arena.get_meta(meta) if arena.has_meta(meta) else null
	if combat == null or svc == null:
		printerr("car numbers still: no car combat")
		return
	var cars: Array = svc.get(&"cars")
	for car: Object in cars:
		var at: Vector2 = car.get(&"pos")
		@warning_ignore("return_value_discarded")
		combat.emit_signal(&"car_damaged", car.get(&"id"), 3.5, &"pistol", at)
