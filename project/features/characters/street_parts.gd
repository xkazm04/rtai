class_name StreetParts
extends RefCounted
## Dress the existing overhead rig, including its rim, without adding a drawable.
## The last pose can be copied by GibCut. A pooled actor must return every part.

const KIT: StringName = &"street_parts"
const WORK_COAT: String = "torso_overalls"
const BRIM: String = "head_hat"
const GOLD: int = 5

var _slots: Array[Slot] = []
var _used: int


class Slot:
	extends RefCounted
	var sprite: Sprite2D
	var tex: Texture2D
	var printing: Material
	var offset: Vector2
	var scale: Vector2

	func save(part: Sprite2D) -> void:
		sprite = part
		tex = part.texture
		printing = part.material
		offset = part.offset
		scale = part.scale

	func restore() -> void:
		if is_instance_valid(sprite):
			sprite.texture = tex
			sprite.material = printing
			sprite.offset = offset
			sprite.scale = scale
		sprite = null


static func prepare() -> void:
	@warning_ignore_start("return_value_discarded")
	PartLibrary.texture("ped", WORK_COAT)
	PartLibrary.texture("ped", BRIM)
	@warning_ignore_restore("return_value_discarded")


static func wear(rig: CutRig, kind: StringName) -> void:
	if kind == &"patrol_cop":
		return
	if not rig.has_meta(KIT):
		rig.set_meta(KIT, StreetParts.new())
	var parts: StreetParts = rig.get_meta(KIT)
	parts._draw(rig, kind)


static func restore(rig: CutRig) -> void:
	if not rig.has_meta(KIT):
		return
	var parts: StreetParts = rig.get_meta(KIT)
	for i: int in parts._used:
		parts._slots[i].restore()
	parts._used = 0


func _save(part: Sprite2D) -> void:
	if _slots.size() == _used:
		_slots.append(Slot.new())
	_slots[_used].save(part)
	_used += 1


func _draw(rig: CutRig, kind: StringName) -> void:
	if kind == &"contractor":
		_swap(rig, rig.head_spr, BRIM, Vector2(1.37, 1.65))
		_swap(rig, rig.torso_spr, WORK_COAT, Vector2(1.13, 1.04))
		_coat(rig, rig.torso_spr)
	elif kind in [&"robot_thug", &"robot_gunner"]:
		var heavy: bool = kind == &"robot_thug"
		for side: RigLimbs in rig.sides:
			_save(side.upper)
			_save(side.fore)
			side.upper.scale.y *= 1.22 if heavy else 0.80
			side.fore.scale.y *= 1.18 if heavy else 0.80
		if not heavy:
			_save(rig.head_spr)
			_coat(rig, rig.head_spr)


func _coat(rig: CutRig, part: Sprite2D) -> void:
	if not rig.plan.raw_parts:
		part.material = PartMaterials.get_mat(PartMaterials.PartKind.PART, rig.is_tinted(), GOLD)


func _swap(rig: CutRig, part: Sprite2D, name: String, fit: Vector2) -> void:
	var source: Texture2D = part.texture
	var target: Texture2D = PartLibrary.texture("ped", name)
	var scale: Vector2 = source.get_size() * fit / target.get_size()
	for rim: Sprite2D in rig.halos:
		if rim.texture == source and rim.get_parent() == part.get_parent():
			_fit(rim, target, scale)
	_fit(part, target, scale)


func _fit(part: Sprite2D, texture: Texture2D, scale: Vector2) -> void:
	_save(part)
	part.texture = texture
	part.offset = -0.5 * texture.get_size()
	part.scale *= scale
