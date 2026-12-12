extends GutTest
## At 150 ms, can a player looking only at Torque's outline tell the moves apart?
## Sample the production card transform at a fixed sole, without travel, FX or colour.

const SAMPLE: int = 9
const HALF_WIDTH: int = 96
const HALF_COVER: int = 19
const MIN_DIFFERENCE: float = 0.25

var _spec: BossSpec = BossSpec.shipped(&"torque")
var _sheet: CastCards.Sheets = TorqueWardrobe.dressed(
	CastCards.shipped().lookup(TorqueCard.ID, "p55")
)
var _ink: Image = Image.load_from_file(ProjectSettings.globalize_path(_sheet.attack))


func _sample(
	f: BossFight, card: TorqueCard, id: StringName, facing: Vector2, tick: int = SAMPLE
) -> PackedByteArray:
	f.body.facing = facing
	f.begin(_spec.attacks[id], facing * 2.0)
	f.t = tick
	f.locked = f.tell_left() <= f.attack.lock
	return _mask(f, card)


func _mask(f: BossFight, card: TorqueCard) -> PackedByteArray:
	card.update_boss(f, f.moves as TorqueMoves)
	assert_eq(card.texture.resource_path, _sheet.attack)
	var inverse: Transform2D = card.transform.affine_inverse()
	var cell: Vector2 = card.get_rect().size
	var start: Vector2 = Vector2(card.frame_coords) * cell
	var bits: PackedByteArray = PackedByteArray()
	for y: int in range(-120, 32):
		for x: int in range(-HALF_WIDTH, HALF_WIDTH):
			var uv: Vector2 = inverse * Vector2(x + 0.5, y + 0.5) - card.offset
			if card.flip_h:
				uv.x = cell.x - uv.x
			var inside: bool = uv.x >= 0 and uv.x < cell.x and uv.y >= 0 and uv.y < cell.y
			var p: Vector2i = Vector2i(start + uv)
			@warning_ignore("return_value_discarded")
			bits.append(int(inside and _ink.get_pixelv(p).a >= 0.5))
	return bits


func _difference(a: PackedByteArray, b: PackedByteArray) -> float:
	var either: int = 0
	var changed: int = 0
	for i: int in a.size():
		either += a[i] | b[i]
		changed += a[i] ^ b[i]
	return float(changed) / float(maxi(either, 1))


## One 1.2 m body centred on the sole at 32 px/m. Remove the centre on
## every scanline, leaving only the outside arms, shoulders and feet.
func _hide_centre(mask: PackedByteArray) -> void:
	for i: int in mask.size():
		var x: int = i % (2 * HALF_WIDTH) - HALF_WIDTH
		if x >= -HALF_COVER and x < HALF_COVER:
			mask[i] = 0


func _measure(brain: bool, tick: int = SAMPLE, covered: bool = false) -> float:
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(_spec, rng.stream(_spec.rng), Vector2.ZERO)
	if brain:
		f.brain = BossBrain.new(f, rng.stream(&"pose"))
	f.start()
	var card: TorqueCard = autofree(TorqueCard.new())
	card.pose.sheets = _sheet
	card.size_k = TorqueTuning.shipped().card_k * TorqueWardrobe.OWN_K
	var total: float = 0.0
	var least: float = 1.0
	var worst: String = ""
	var count: int = 0
	for octant: int in 8:
		var masks: Dictionary[StringName, PackedByteArray] = {}
		for id: StringName in _spec.attacks:
			var face: Vector2 = Vector2.from_angle(PI * 0.25 * octant)
			var mask: PackedByteArray = _sample(f, card, id, face, tick)
			if covered:
				_hide_centre(mask)
			for other: StringName in masks:
				var d: float = _difference(mask, masks[other])
				total += d
				count += 1
				if d < least:
					least = d
					worst = "%s/%s at %d" % [other, id, octant]
			masks[id] = mask
	var fmt: String = "brain %s tick %d covered %s, %d pairs, mean %.4f, min %.4f (%s)"
	Log.info("torque", fmt % [brain, tick, covered, count, total / count, least, worst])
	return least


func test_all_nine_tells_separate_in_every_octant() -> void:
	assert_eq(_measure(false), 0.0, "legacy shared draw-back")
	assert_gte(_measure(true), MIN_DIFFERENCE)


func test_the_outside_contour_carries_the_read_by_tick_seven() -> void:
	assert_eq(_measure(false, 7, true), 0.0, "legacy edges")
	assert_gte(_measure(true, 7, true), MIN_DIFFERENCE)


func test_the_held_beat_has_its_own_outline_in_all_eight_facings() -> void:
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(_spec, rng.stream(_spec.rng), Vector2.ZERO)
	f.brain = BossBrain.new(f, rng.stream(&"pose"))
	f.start()
	var moves: TorqueMoves = f.moves as TorqueMoves
	moves.phrase = TorquePhrase.new(moves.tuning, rng.stream(&"pause"))
	var card: TorqueCard = autofree(TorqueCard.new())
	card.pose.sheets = _sheet
	card.size_k = moves.tuning.card_k * TorqueWardrobe.OWN_K
	var least: float = 1.0
	var worst: String = ""
	for octant: int in 8:
		var face: Vector2 = Vector2.from_angle(PI * 0.25 * octant)
		f.body.facing = face
		f.state = BossFight.State.IDLE
		f.t = SAMPLE
		moves.phrase.hold = 12
		var waiting: PackedByteArray = _mask(f, card)
		moves.phrase.hold = 0
		for id: StringName in _spec.attacks:
			var d: float = _difference(waiting, _sample(f, card, id, face))
			if d < least:
				least = d
				worst = "%s at %d" % [id, octant]
	Log.info("torque", "hold / attack tick 9, 72 pairs, min %.4f (%s)" % [least, worst])
	assert_gte(least, MIN_DIFFERENCE)
