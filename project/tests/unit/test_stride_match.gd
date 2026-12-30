extends GutTest

## Older armed grids that keep their own length (rivet_motion.json armed_cycle_cell): the walks of
## these have no row for each boot. The list only shrinks.
const OWN_LENGTH: PackedStringArray = ["flamethrower", "gatling", "katana", "plasma_rifle"]


func test_distance_and_cadence_follow_the_measured_support_path() -> void:
	# A planted foot moves 12 texels over three of eight pose advances, at 2 world px/texel.
	var length: float = StrideMatch.cycle_length(12, 3, 8, 2)
	assert_eq(length, 64.0)
	assert_eq(StrideMatch.cadence(96.0, length, 2.0), 1.5)
	assert_eq(StrideMatch.cadence(192.0, length, 2.0), 2.0)
	assert_eq(StrideMatch.cadence(0.0, length, 2.0), 0.0)
	assert_eq(StrideMatch.cadence(1.0, 0.0, 2.0), 0.0)
	assert_eq(StrideMatch.cycle_length(12, 0, 8, 2), 0.0)


func test_one_column_cycle_and_sub_hertz_cap() -> void:
	assert_eq(StrideMatch.cycle_length(6.0, 1, 1, 0.5), 3.0)
	assert_eq(StrideMatch.cadence(12.0, 3.0, 0.5), 0.5)
	assert_eq(StrideMatch.cadence(12.0, 3.0, 0.0), 0.0)


func test_pistol_profile_follows_each_boot_and_other_rows_keep_their_cycle() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = load("res://features/characters/art/view/p55/rivet_walk_eq_pistol.png")
	card.hframes = 4
	card.vframes = 8
	card.frame_coords = Vector2i(0, 2)
	assert_eq(StrideMatch.profile_cycle(card, 1.0, 101.0), 86.0)
	card.frame_coords = Vector2i(2, 2)
	assert_eq(StrideMatch.profile_cycle(card, 1.0, 101.0), 84.0)
	card.frame_coords = Vector2i(1, 3)
	assert_eq(StrideMatch.profile_cycle(card, 1.0, 101.0), 101.0)
	card.texture = load("res://features/characters/art/view/p55/rivet_walk_eq_katana.png")
	card.frame_coords = Vector2i(0, 2)
	assert_eq(StrideMatch.profile_cycle(card, 1.0, 101.0), 101.0)


func test_walk_band_advances_by_the_displayed_pistol_stance() -> void:
	var rig: CutRig = add_child_autofree(CutRig.new())
	var card: Sprite2D = Sprite2D.new()
	rig.add_child(card)
	rig.head_card = card
	var path: String = RivetStrips.DIR + "p55/rivet_walk_eq_pistol.png"
	card.texture = load(path)
	card.set_meta(RivetFrames.ON, path)
	card.hframes = 4
	card.vframes = 8
	card.frame_coords = Vector2i(0, 2)
	rig.speed_now = 2.4 * CharacterRigs.PX_PER_M
	assert_eq(RivetWalk.phase_of(rig, "p55", 0.75), 0.0)
	# At half a world pixel per packed texel each stance spans one pose advance.
	rig.position.x += 21.5 * 0.5
	assert_almost_eq(RivetWalk.phase_of(rig, "p55", 0.75), 0.25, 0.00001)
	card.frame_coords = Vector2i(2, 2)
	rig.position.x += 21.0 * 0.5
	assert_almost_eq(RivetWalk.phase_of(rig, "p55", 0.75), 0.5, 0.00001)


func test_every_sheet_he_walks_from_has_a_step_length_for_each_boot() -> void:
	var seen: int = 0
	for path: String in _sheets("rivet_walk8.png") + _sheets("rivet_walk_eq_"):
		if path.get_file().get_basename().trim_prefix("rivet_walk_eq_") in OWN_LENGTH:
			continue
		var card: Sprite2D = autofree(Sprite2D.new())
		card.texture = load(path)
		card.hframes = 8 if path.ends_with(RivetWalk.STRIP) else 4
		card.vframes = RivetWalk.ROWS
		for col: int in [0, card.hframes >> 1]:
			card.frame_coords = Vector2i(col, StrideMatch.PROFILE_ROW)
			assert_gt(RivetStride.profile_cycle(card, 1.0, -1.0), 0.0, "%s col %d" % [path, col])
		seen += 1
	assert_gt(seen, 20, "the sheets were found")


## Under `stand/` lie the sheets a normal launch draws in place of the shipped ones.
func test_every_redrawn_run_sheet_has_a_row() -> void:
	var seen: int = 0
	for path: String in _sheets(RivetWalk.RUN) + _sheets(RivetWalk.ARMED_RUN):
		if path.contains("/stand/"):
			assert_true(StrideMatch.STANCES.has(path), path)
			seen += 1
	assert_gt(seen, 6, "the sheets were found")


## His sheets at both pitches whose name starts with `head`, shipped and redrawn. A painted twin
## counts as the sheet it paints (RivetPaint.strip), so it is left out.
func _sheets(head: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for dir: String in ["p55/", "p55/stand/", "p70/", "p70/stand/"]:
		for file: String in DirAccess.get_files_at(StrideMatch.ROOT + dir):
			if (
				file.begins_with(head)
				and file.ends_with(".png")
				and not file.ends_with("_paint.png")
			):
				@warning_ignore("return_value_discarded")
				out.append(StrideMatch.ROOT + dir + file)
	return out
