# gdlint: disable=max-public-methods
class_name CitySimNative
extends CitySimBackend
## Adapter over the native CitySim (GDExtension, native/binding). The class is looked up by name,
## never by type, so every script still compiles where the library is not built (the Linux CI
## jobs, a fresh clone): available() says whether it loaded. One call per frame (NAT-02).

const CLASS_NAME: StringName = &"CitySim"

static var reference: bool = false  ## a dev probe reads the twin's own state: best() is it then
var _o: Object = null


static func available() -> bool:
	return ClassDB.class_exists(CLASS_NAME) and ClassDB.can_instantiate(CLASS_NAME)


## The native backend when the library loaded, else the GDScript reference.
static func best() -> CitySimBackend:
	return CitySimNative.new() if available() and not reference else CitySimRef.new()


func _init() -> void:
	if available():
		_o = ClassDB.instantiate(CLASS_NAME)


func backend_name() -> StringName:
	return &"native" if _o != null else &"missing"


func init(seed_value: int) -> void:
	_call(&"init", [seed_value])


func set_radii(ra: float, rb: float, riot: float) -> void:
	_call(&"set_radii", [ra, rb, riot])


func stamp_chunk(cx: int, cy: int, tiles: PackedByteArray, cells: PackedByteArray) -> void:
	_call(&"stamp_chunk", [cx, cy, tiles, cells])


func clear_chunk(cx: int, cy: int) -> void:
	_call(&"clear_chunk", [cx, cy])


func cell_at(x: float, y: float) -> int:
	# Object.call, not _call's callv: no Array a call (the blood drops ask ~160 times a riot tick, L22)
	var c: Variant = _o.call(&"cell_at", x, y) if _o != null else null
	return c if c is int else 0


## One tick of the blood drops' flight in C++ (view only), or an empty Callable on an older DLL.
func blood_step() -> Callable:
	return blood_step_call if _o != null and _o.has_method(&"step_blood_drops") else Callable()


func blood_step_call(
	pos: PackedVector2Array,
	vel: PackedVector2Array,
	life: PackedInt32Array,
	drag: float,
	land: float
) -> Array:
	return _o.call(&"step_blood_drops", pos, vel, life, drag, land, SimConst.PX_PER_M)


func tile_at(x: float, y: float) -> int:
	var t: Variant = _call(&"tile_at", [x, y])
	return t if t is int else 0


func spawn(spec: PackedFloat64Array) -> int:
	var slot: Variant = _call(&"spawn", [spec])
	return slot if slot is int else -1


func set_riot_centre(i: int, x: float, y: float) -> void:
	_call(&"set_riot_centre", [i, x, y])


func kill(i: int) -> void:
	_call(&"kill", [i])


func strike(i: int, vx: float, vy: float, lethal: bool) -> void:
	_call(&"strike", [i, vx, vy, lethal])


func scare(x: float, y: float) -> void:
	# A DLL built before the entry (other lanes' copies) skips it; parity catches the drift.
	if _o != null and _o.has_method(&"scare"):
		_call(&"scare", [x, y])


func set_obstacles(xy: PackedFloat64Array) -> void:
	_call(&"set_obstacles", [xy])


func set_heat(level: int, x: float, y: float) -> void:
	_call(&"set_heat", [level, x, y])


func set_traffic(mode: int) -> void:
	# A DLL built before the entry keeps the old traffic; the parity gate catches the drift.
	if _o != null and _o.has_method(&"set_traffic"):
		_call(&"set_traffic", [mode])


func set_free_spot(mode: int) -> void:
	if _o != null and _o.has_method(&"set_free_spot"):  # as set_traffic
		_call(&"set_free_spot", [mode])


func set_swing_back(mode: int) -> void:
	if _o != null and _o.has_method(&"set_swing_back"):  # as set_traffic
		_call(&"set_swing_back", [mode])


func set_city_spell(mode: int) -> void:
	if _o != null and _o.has_method(&"set_city_spell"):  # as set_traffic
		_call(&"set_city_spell", [mode])


func set_shown(x0: float, y0: float, x1: float, y1: float) -> void:
	if _o != null and _o.has_method(&"set_shown"):  # as set_traffic
		_call(&"set_shown", [x0, y0, x1, y1])


func get_out(i: int, x: float, y: float, late: float) -> void:
	if _o != null and _o.has_method(&"get_out"):
		_call(&"get_out", [i, x, y, late])


func heat_level() -> int:
	var h: Variant = _call(&"heat_level", [])
	return h if h is int else -1


func set_police(tune: PackedFloat64Array) -> void:
	_call(&"set_police", [tune])


func set_car_state(i: int, state: int) -> void:
	_call(&"set_car_state", [i, state])


func step(dt: float, camx: float, camy: float, tgx: float, tgy: float) -> void:
	_call(&"step", [dt, camx, camy, tgx, tgy])


func get_counters() -> PackedInt32Array:
	var c: Variant = _call(&"get_counters", [])
	return c if c is PackedInt32Array else PackedInt32Array()


func snapshot() -> PackedFloat64Array:
	var s: Variant = _call(&"snapshot", [])
	return s if s is PackedFloat64Array else PackedFloat64Array()


func set_body(spec: PackedFloat64Array) -> void:
	_call(&"set_body", [spec])


func body_result() -> PackedFloat64Array:
	var r: Variant = _call(&"body_result", [])
	return r if r is PackedFloat64Array else PackedFloat64Array()


func set_render(mms: Array[RID], clips: PackedInt32Array, hips: Vector2 = Vector2.ZERO) -> void:
	_call(&"set_render", [Array(mms), clips, hips])


func write_render(vx0: float, vy0: float, vx1: float, vy1: float) -> void:
	_call(&"write_render", [vx0, vy0, vx1, vy1])


func get_render_counts() -> PackedInt32Array:
	var c: Variant = _call(&"get_render_counts", [])
	return c if c is PackedInt32Array else PackedInt32Array()


func flow_stats() -> PackedInt32Array:
	var s: Variant = _call(&"flow_stats", [])
	return s if s is PackedInt32Array else PackedInt32Array()


func flow_dist(x: float, y: float) -> int:
	var d: Variant = _call(&"flow_dist", [x, y])
	return d if d is int else -1


func sight(x0: float, y0: float, x1: float, y1: float) -> bool:
	var s: Variant = _call(&"sight", [x0, y0, x1, y1])
	return s if s is bool else false


func cop_sees(x: float, y: float, r: float) -> bool:
	var s: Variant = _call(&"cop_sees", [x, y, r])
	return s if s is bool else false


func set_rig_slots(slots: PackedInt32Array) -> void:
	_call(&"set_rig_slots", [slots])


func set_person_px(px: float) -> void:
	_call(&"set_person_px", [px])


func get_variants() -> PackedByteArray:
	var v: Variant = _call(&"get_variants", [])
	return v if v is PackedByteArray else PackedByteArray()


func _call(method: StringName, args: Array) -> Variant:
	return _o.callv(method, args) if _o != null else null
