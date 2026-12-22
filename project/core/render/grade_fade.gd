class_name GradeFade
extends RefCounted
## n39 gfx round 4: the time-of-day grade falling from one row to another (lights.json
## `grades`) over a number of sim ticks, for a place whose sky changes inside a run
## (sky_places.json: the gauntlet's later blocks). LightLayer.fade_grade makes one; LightLayer.step
## feeds it the tick. The shader keys are LightLayer.GRADE_KEYS; a key a row lacks reads as the
## identity (1; NIL_KEYS 0). Render only.

## The share of the fall at which the lamps come on (LightLayer.grade_changed).
const LAMPS_AT: float = 0.5
## The keys whose identity is 0 (the others' is 1).
const NIL_KEYS: Array[StringName] = [&"accent_keep", &"warmth"]

var to_id: StringName = &"day"
var from_row: Dictionary = {}
var to_row: Dictionary = {}
var ticks: int = 0
var start: int = -1


func _init(from: Dictionary, to: Dictionary, length_ticks: int) -> void:
	from_row = from
	to_row = to
	ticks = maxi(length_ticks, 0)


## A fall of `layer` from its grade to `id` (unknown = day), the rect showing its first row now.
static func begin(layer: LightLayer, id: StringName, length_ticks: int) -> GradeFade:
	var to: StringName = id if layer.grades.has(id) else &"day"
	var start_row: Dictionary = layer.grades.get(layer.grade, {})
	var end_row: Dictionary = layer.grades.get(to, {})
	var f: GradeFade = GradeFade.new(start_row, end_row, length_ticks)
	f.to_id = to
	f.write(layer.grade_material(), 0.0)
	return f


## One step of the fall on `layer` at sim tick `tick`: half-way down its lamps answer the new
## grade (grade_changed); at the end the layer holds the row exactly. True when done.
func advance(layer: LightLayer, tick: int) -> bool:
	var done: bool = step(layer.grade_material(), tick)
	if layer.grade != to_id and (done or lamps_due(tick)):
		layer.grade = to_id
		layer.grade_changed.emit(to_id)
	if done:
		layer.set_grade(to_id)
	return done


## The share of the fall at sim tick `tick` (the first tick fed is 0).
func t_at(tick: int) -> float:
	if start < 0:
		start = tick
	if ticks <= 0:
		return 1.0
	return clampf(float(tick - start) / float(ticks), 0.0, 1.0)


## Writes the blended row into `mat` at `tick`; true once the fall is done.
func step(mat: ShaderMaterial, tick: int) -> bool:
	var t: float = t_at(tick)
	write(mat, t)
	return t >= 1.0


## True once the fall has passed LAMPS_AT at sim tick `tick`.
func lamps_due(tick: int) -> bool:
	return t_at(tick) >= LAMPS_AT


## Writes the row a share `t` (0..1, eased) of the way from `from_row` to `to_row` into `mat`.
func write(mat: ShaderMaterial, t: float) -> void:
	var e: float = smoothstep(0.0, 1.0, t)
	for key: StringName in LightLayer.GRADE_KEYS:
		mat.set_shader_parameter(key, lerpf(value(from_row, key), value(to_row, key), e))


static func value(row: Dictionary, key: StringName) -> float:
	return row.get(String(key), 0.0 if key in NIL_KEYS else 1.0)
