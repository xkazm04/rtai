class_name CrowdUpright
extends RefCounted
## n45 (--crowd-upright-n45): the far crowd stands on its feet. The sim turns every far body by its
## heading, right for figures drawn from straight above; under the raised camera a figure is an
## upright card, and a turned card lies down. This is the atlas for that camera: the near people's
## own cards, eleven people x five facings x (stand + four strides), then each one
## falling and lying. The
## vertex stage (crowd_upright_vertex.gdshaderinc) turns the card back, reads the facing from the
## turn, and picks the person his slot is near by. Layout and tables only; CrowdUprightBaker fills
## the texture.

const FLAG: String = "--crowd-upright-n45"
const KEYLINE_SHADER: String = "res://features/characters/crowd_upright.gdshader"
## The people: a crowd look (RigVariant.crowd) and which of its two card rows (StreetCrowdCards).
const LOOK: PackedInt32Array = [0, 1, 1, 2, 3, 4, 4, 7, 7, 5, 6]
const ALT: PackedInt32Array = [0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0]
const PEOPLE: int = 11
## From this person on they are officers (3.4 m/s at most in the city: near ones walk too).
const FIRST_COP: int = 9
## Facing (RigHeadCard's frame: front, front side, side, back side, back) -> its heading (deg).
const FACING_DEG: PackedFloat32Array = [90.0, 45.0, 0.0, -45.0, -90.0]
const POSES: int = 5
const COLS: int = 25
## A standing tile and the walker's spot in it, in atlas px (CrowdAtlas.BAKE_ZOOM px a world px).
const TILE: Vector2i = Vector2i(128, 144)
const FEET: Vector2i = Vector2i(50, 124)
## A person's tiles in the fallen's rows: the fall (to the side), then lying in each facing. The
## spot he stood on moves with the facing, so the body has room; across it is drawn FALL_X narrower.
const FALLS: int = 6
const FALL_FEET: PackedVector2Array = [
	Vector2(48, 116),
	Vector2(80, 0),
	Vector2(24, 24),
	Vector2(6, 104),
	Vector2(14, 130),
	Vector2(40, 142),
]
const FALL_TILE: Vector2i = Vector2i(160, 176)
const FALL_COLS: int = 20
const FALL_ROWS: int = 4
const SIZE: Vector2i = Vector2i(COLS * TILE.x, PEOPLE * TILE.y + FALL_ROWS * FALL_TILE.y)
## slot_bits: ten bits of build, ten of tone, one for the card row.
const LEVELS: int = 1023


static func on() -> bool:
	return LaunchArgs.on(FLAG) and CrowdAtlas.drawn_fall(ViewMode.shared())


## The near cards have a paper keyline one screen pixel wide (CardKeyline): the far ones too.
static func shader_path() -> String:
	return KEYLINE_SHADER if CardKeyline.on() else CrowdAtlas.SHADER_PATH


## The standing tile's top left.
static func tile_at(person: int, facing: int, pose: int) -> Vector2i:
	return Vector2i(facing * POSES + pose, person) * TILE


static func fall_at(person: int, tile: int) -> Vector2i:
	var n: int = person * FALLS + tile
	var at: Vector2i = Vector2i(n % FALL_COLS, floori(n / float(FALL_COLS)))
	return Vector2i(0, PEOPLE * TILE.y) + at * FALL_TILE


## Which of a look's two card rows an actor draws near by.
static func alt_of(actor: int) -> int:
	var pool: PackedStringArray = StreetCrowdCards.POOLS["jacket-hair"]
	return pool.find(StreetCrowdCards.pick("jacket-hair", actor))


## The person drawn for a crowd look and card row.
static func person_of(look: int, alt: int) -> int:
	for p: int in PEOPLE:
		if LOOK[p] == look and (ALT[p] == alt or LOOK.count(look) == 1):
			return p
	return 0


## An actor who draws as this person near by.
static func actor_of(person: int) -> int:
	return 0 if alt_of(0) == ALT[person] else _first(ALT[person])


static func _first(alt: int) -> int:
	for actor: int in SimConst.CAP:
		if alt_of(actor) == alt:
			return actor
	return 0


## What the shader needs of a slot's person, whole numbers a float holds: build, tone, card row.
static func slot_bits(slot: int) -> int:
	var build: int = roundi((StreetCrowdCards.vary(slot, 3) * 0.5 + 0.5) * LEVELS)
	var tone: int = roundi((StreetCrowdCards.vary(slot, 17) * 0.5 + 0.5) * LEVELS)
	return build + (LEVELS + 1) * (tone + (LEVELS + 1) * alt_of(slot))


## `carried`: how far a blow throws a body (world px); a man merely knocked down is not thrown.
static func configure(m: ShaderMaterial, carried: float) -> void:
	var people: PackedInt32Array = PackedInt32Array()
	for look: int in CrowdAtlas.LOOKS:
		people.append_array([person_of(look, 0), person_of(look, 1)])
	var slots: PackedFloat32Array = PackedFloat32Array()
	for slot: int in SimConst.CAP:
		@warning_ignore("return_value_discarded")
		slots.append(slot_bits(slot))
	m.set_shader_parameter("upright", true)
	m.set_shader_parameter("up_people", people)
	m.set_shader_parameter("body_scales", slots)
	m.set_shader_parameter("up_size", Vector2(SIZE))
	m.set_shader_parameter("up_tile", Vector2(TILE))
	m.set_shader_parameter("up_fall_tile", Vector2(FALL_TILE))
	m.set_shader_parameter("up_feet", Vector2(FEET))
	m.set_shader_parameter("up_fall_feet", FALL_FEET)
	var thrown: Vector2 = Vector2(0.0, carried * CrowdAtlas.BAKE_ZOOM)
	m.set_shader_parameter("up_thrown", ViewMode.shared().zoom_of(1.0) * thrown)
	m.set_shader_parameter("up_fall_row", float(PEOPLE * TILE.y))
	var spread: Vector2 = Vector2(StreetCrowdCards.SCALE_VAR, StreetCrowdCards.COP_SCALE_VAR)
	m.set_shader_parameter("up_spread", spread)
	m.set_shader_parameter("up_tone", StreetCrowdCards.VALUE_VAR)
