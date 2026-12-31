class_name CrowdRemains
extends Node2D
## A dead passer-by stays where he lies (n45; `--bystander-steps-n45=off` is the before).
## The city sim drops every body after 8 s, between one frame and the next, while his blood
## stays; the fight's own dead lie until Rivet is far off (RoamPocket.PRUNE_M), and these now
## do too. View only: it reads the crowd's snapshot, and draws what was drawn: the rig's lying
## sprites where a rig had them, else one copy of the atlas instance the sim wrote.

const FLAG: String = "--bystander-steps-n45"
const PX: float = SimConst.PX_PER_M
## As far off as the fight drops its own dead (m).
const FAR_M: float = 90.0
const CAP: int = 48


class Body:
	var slot: int
	var at: Vector2
	var heading: Vector2
	var cell: int
	## The rig's lying sprites; empty = an atlas instance draws it.
	var parts: Array[Node2D] = []


## The bodies kept, oldest first.
var left: Array[Body] = []
## n45: an officer lies in the drawing he stood in (ShieldTrue).
var shields: bool = false
var _dead: Dictionary[int, Body] = {}
var _flat: MultiMeshInstance2D = null
var _clips: PackedInt32Array = PackedInt32Array()


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## Under the living of `rigs` and of the crowd `people`, whose sheet and material it shares.
func mount(rigs: Node2D, people: MultiMeshInstance2D) -> void:
	z_index = -1
	rigs.add_child(self)
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.use_custom_data = true
	mm.mesh = people.multimesh.mesh
	mm.instance_count = CAP
	mm.visible_instance_count = 0
	mm.custom_aabb = people.multimesh.custom_aabb
	_flat = MultiMeshInstance2D.new()
	_flat.multimesh = mm
	people.add_sibling(_flat)
	people.get_parent().move_child(_flat, people.get_index())
	_flat.z_index = people.z_index
	_flat.texture = people.texture
	_flat.material = people.material
	_flat.texture_filter = people.texture_filter


## One view step, before the rigs move on: a body that was in `snap` and is not now is kept.
## `near` is Rivet (m); `rest` and `rig_of` are where a rig's lying sprites are.
func observe(
	snap: PackedFloat64Array,
	variants: PackedByteArray,
	near: Vector2,
	rest: StreetDeadRest,
	rig_of: Callable
) -> void:
	var now: Dictionary[int, Body] = {}
	var r: int = 0
	while r + SimConst.SNAP_STRIDE <= snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		if int(snap[r + 2]) == SimConst.M_DEAD and _person(int(snap[r + 1])):
			var body: Body = _read(snap, r, variants)
			now[body.slot] = body
		r += SimConst.SNAP_STRIDE
	var changed: bool = false
	for slot: int in _dead:
		if not now.has(slot) and _dead[slot].at.distance_to(near) < FAR_M:
			var rig: CutRig = rig_of.call(slot)
			_keep(_dead[slot], rest.take(slot, rig))
			changed = true
	_dead = now
	for i: int in range(left.size() - 1, -1, -1):
		if left[i].at.distance_to(near) > FAR_M:
			_drop(i)
			changed = true
	while left.size() > CAP:
		_drop(_furthest(near))
	if changed:
		_redraw()


## The body to let go when there are too many: the one furthest from Rivet, so nobody sees it go.
func _furthest(near: Vector2) -> int:
	var at: int = 0
	for i: int in left.size():
		if left[i].at.distance_squared_to(near) > left[at].at.distance_squared_to(near):
			at = i
	return at


## The kept bodies as the crowd's snapshot had them: CityOcclusion hides them under a roof as
## before.
func rows() -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	@warning_ignore("return_value_discarded")
	out.resize(left.size() * SimConst.SNAP_STRIDE)
	for i: int in left.size():
		var r: int = i * SimConst.SNAP_STRIDE
		out[r] = left[i].slot
		out[r + 1] = SimConst.K_PED
		out[r + 2] = SimConst.M_DEAD
		out[r + 4] = left[i].at.x
		out[r + 5] = left[i].at.y
	return out


static func _person(kind: int) -> bool:
	return kind == SimConst.K_PED or kind == SimConst.K_COP


## The atlas cell is the last of the fall, as the sim picks it for a body long dead.
func _read(snap: PackedFloat64Array, r: int, variants: PackedByteArray) -> Body:
	if _clips.is_empty():
		_clips = CrowdAtlas.clip_table()
	var b: Body = Body.new()
	b.slot = int(snap[r])
	b.at = Vector2(snap[r + 4], snap[r + 5])
	b.heading = Vector2(snap[r + 6], snap[r + 7])
	var look: int = variants[b.slot]
	if shields and int(snap[r + 1]) == SimConst.K_COP:
		look = ShieldTrue.look_of(look)
	var row: int = CitySimClips.row_of(int(snap[r + 1]), look, b.slot)
	var clip: int = (row * SimConst.CLIPS + CitySimClips.DEATH) * 3
	b.cell = _clips[clip] + maxi(_clips[clip + 1], 1) - 1 if clip + 1 < _clips.size() else 0
	return b


func _keep(body: Body, parts: Array[Node2D]) -> void:
	for part: Node2D in parts:
		part.reparent(self)
	body.parts = parts
	left.append(body)


func _drop(i: int) -> void:
	for part: Node2D in left[i].parts:
		part.queue_free()
	left.remove_at(i)


## The atlas copies, written as CitySimRender writes a person: x axis along the heading.
func _redraw() -> void:
	if _flat == null:
		return
	var size: float = CrowdAtlas.cell_world_px()
	var n: int = 0
	for b: Body in left:
		if not b.parts.is_empty() or n >= CAP:
			continue
		var x: Vector2 = b.heading * size
		var y: Vector2 = Vector2(-b.heading.y, b.heading.x) * size
		_flat.multimesh.set_instance_transform_2d(n, Transform2D(x, y, b.at * PX))
		# z: his drawing is settled, whoever has his slot now (crowd_atlas_vertex.gdshaderinc)
		var settled: float = 1.0 if shields else 0.0
		_flat.multimesh.set_instance_custom_data(n, Color(b.cell, b.slot + 1, settled, 0.0))
		n += 1
	_flat.multimesh.visible_instance_count = n
