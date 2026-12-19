extends GutTest
## A short game should release its views. Check each contact feed separately to
## identify the reference retaining a closed arena, then exercise the combined stack.

var _mode: StringName


func before_each() -> void:
	_mode = ImpactFlag.mode
	ImpactFlag.mode = &"on"


func after_each() -> void:
	ImpactFlag.mode = _mode


func _watch(parts: Array[String]) -> WeakRef:
	var a: CombatArena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(3).stream(&"combat")
	)
	a.duel = Duel.make(true, false)
	var link: ReactLink = ReactLink.make(a) if "react" in parts else null
	var blood: Callable = func() -> CombatBlood: return null
	if "watch" in parts:
		var clash: ClashWatch = ClashWatch.new(a)
		clash.bind()
	if "camera" in parts:
		ImpactFx.offer_cam(a, FeelCam.attach(a, null))
	if "full" in parts:
		ShieldSparks.wire(link, a, blood)
	if "sparks" in parts:
		@warning_ignore("return_value_discarded")
		TypeSparks.attach(a)
	if "melee" in parts:
		@warning_ignore("return_value_discarded")
		ShieldSparks.melee(a, blood)
	return weakref(a)


func test_contact_listener() -> void:
	assert_true(_watch(["react"]).get_ref() == null)


func test_clash_listener() -> void:
	assert_true(_watch(["watch"]).get_ref() == null)


func test_camera_offer() -> void:
	assert_true(_watch(["camera"]).get_ref() == null)


func test_typed_sparks() -> void:
	assert_true(_watch(["sparks"]).get_ref() == null)


func test_melee_sparks() -> void:
	assert_true(_watch(["melee"]).get_ref() == null)


func test_contact_sparks() -> void:
	assert_true(_watch(["react", "full"]).get_ref() == null)


func test_combined_contact_session() -> void:
	assert_true(_watch(["watch", "camera", "sparks", "react", "full"]).get_ref() == null)
