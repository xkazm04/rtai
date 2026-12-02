class_name FoeSigRow
extends RefCounted

var kind: StringName
var swap_ticks: int
var flank_deg: float = 0.0
var flank_cover: bool = false
var leg_commit: bool = false  # wk 04 AI-03 (FoeSigPairLeg)
var rank_hold: bool = false
var run_k: float = 1.0
var wall_gap_m: float
var plate_front_mult: float = -1.0  # A missing override inherits the archetype's shield.
var peek_out_m: float
var hide_ticks: int
var plant_ticks: int
var planted_turn_rad_per_tick: float
var side_step_m: float
var side_step_mps: float
var burst_rounds: int
var burst_gap_ticks: int
var burst_damage_scale: float
var still_mps: float
var still_ticks: int
var still_tell_ticks: int
var shift_deg: float
var shift_mps: float
var screen_m: float
var ally_m: float
var march_ticks: int
var stop_m: float
var scan_rad: float
var beam_rad: float
var post_rad_per_tick: float


static func from_row(t: DataTable, row: Dictionary) -> FoeSigRow:
	var sig: FoeSigRow = FoeSigRow.new()
	sig.kind = StringName(t.text(row, "kind"))
	if sig.kind == &"wall":
		sig.wall_gap_m = t.num(row, "wall_gap_m")
		if row.has("plate_front_mult"):
			sig.plate_front_mult = t.num(row, "plate_front_mult")
		sig.rank_hold = row.get("rank_hold", false) == true
	if sig.kind == &"pair":
		sig.swap_ticks = CombatTuning.ticks(t.num(row, "swap_s"))
		sig.flank_deg = row.get("flank_deg", 0.0)
		if row.has("run_k"):
			sig.run_k = t.num(row, "run_k")
		sig.flank_cover = row.get("flank_cover", false) == true
		sig.leg_commit = row.get("leg_commit", false) == true
	if sig.kind == &"peek":
		sig.peek_out_m = t.num(row, "peek_out_m")
		sig.hide_ticks = CombatTuning.ticks(t.num(row, "hide_s"))
	if sig.kind == &"plant":
		sig.plant_ticks = CombatTuning.ticks(t.num(row, "plant_s"))
		sig.planted_turn_rad_per_tick = (
			deg_to_rad(t.num(row, "planted_turn_deg_s")) * SimClock.TICK_DT
		)
		sig.side_step_m = t.num(row, "side_step_m")
		sig.side_step_mps = t.num(row, "side_step_mps")
		sig.burst_rounds = t.integer(row, "burst_rounds")
		sig.burst_gap_ticks = CombatTuning.ticks(t.num(row, "burst_gap_s"))
		sig.burst_damage_scale = t.num(row, "burst_damage_scale")
	if sig.kind == &"still":
		sig.still_mps = t.num(row, "still_mps")
		sig.still_ticks = CombatTuning.ticks(t.num(row, "still_s"))
		sig.still_tell_ticks = CombatTuning.ticks(t.num(row, "still_tell_s"))
	if sig.kind == &"shift":
		sig.shift_deg = t.num(row, "shift_deg")
		sig.shift_mps = t.num(row, "shift_mps")
	if sig.kind == &"screen":
		sig.screen_m = t.num(row, "screen_m")
		sig.ally_m = t.num(row, "ally_m")
	_read_machines(sig, t, row)
	return sig


## n35 coverage V3: the sentry's scan and the war machine's siege.
static func _read_machines(sig: FoeSigRow, t: DataTable, row: Dictionary) -> void:
	if sig.kind == &"siege":
		sig.march_ticks = CombatTuning.ticks(t.num(row, "march_s"))
		sig.stop_m = t.num(row, "stop_m")
		sig.plant_ticks = CombatTuning.ticks(t.num(row, "plant_s"))
	if sig.kind == &"scan":
		sig.scan_rad = deg_to_rad(t.num(row, "scan_deg"))
		sig.beam_rad = deg_to_rad(t.num(row, "beam_deg"))
		sig.post_rad_per_tick = deg_to_rad(t.num(row, "post_deg_s")) * SimClock.TICK_DT
