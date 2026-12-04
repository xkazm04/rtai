class_name AcidRules
extends RefCounted
## data/tables/acid_look.json (gtai.acid-look/1): the weekend lab's saturated yard. Colours here
## are the one place the palette rule is suspended, and only under --acid-look=on.

const FLAG: String = "--acid-look"
const TABLE: String = "res://data/tables/acid_look.json"
const SCHEMA: String = "gtai.acid-look/1"

var table: DataTable


static func wanted() -> bool:
	return LaunchArgs.on(FLAG)


static func shipped() -> AcidRules:
	var out: AcidRules = AcidRules.new()
	out.table = DataTable.open(TABLE, SCHEMA)
	return out


func section(key: String) -> Dictionary:
	return table.object(table.raw, key)


func rows(key: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for v: Variant in table.array(table.raw, key):
		if v is Dictionary:
			out.append(v)
	return out


func num(row: Dictionary, key: String) -> float:
	return table.num(row, key)


func vec(row: Dictionary, key: String) -> Vector2:
	return table.vec(row, key)


func three(row: Dictionary, key: String) -> Vector3:
	var v: PackedFloat32Array = PackedFloat32Array(table.array(row, key))
	return Vector3(v[0], v[1], v[2])


func colour(row: Dictionary, key: String) -> Color:
	return Color(table.text(row, key))


func art(row: Dictionary, key: String) -> Texture2D:
	return load("res://features/fx/acid/art/%s.png" % table.text(row, key))
