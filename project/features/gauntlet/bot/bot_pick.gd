class_name BotPick
extends RefCounted
## The street adapter supplies bonus rows keyed by their stable offer id.
## wk 02 CL-04 `--pick=scout`: greedy values plus test_player.json pick_values.scout bonuses for a
## weapon EFFECTIVE (BossIntel) against the next boss (`intel.boss`) or the next wave's main
## robot (`intel.robot`). The bot fills `intel` from the session's composer.

var excluded_prefix: String = ""
var _mode: StringName
var _profile: BotProfile
var _rng: RandomNumberGenerator
var _moves_rng: RandomNumberGenerator
var _bonuses: Dictionary


func _init(
	mode: StringName, profile: BotProfile, registry: RngRegistry, bonuses: Dictionary
) -> void:
	_mode = mode
	_profile = profile
	_rng = registry.stream(&"test_player_pick")
	_moves_rng = registry.stream(&"test_player_move_picks")
	_bonuses = bonuses


func pick(
	offered: Array[StringName], wave: int, carry_ref: StringName = &"", intel: Dictionary = {}
) -> StringName:
	if offered.is_empty():
		return &""
	for id: StringName in offered:
		if id.begins_with("master_"):
			return id
	if excluded_prefix.is_empty() and _mode == &"random":
		return offered[_rng.randi_range(0, offered.size() - 1)]
	var best: StringName = &""
	var fallback: StringName = offered[0]
	var low: float = INF
	var high: float = -INF
	for id: StringName in offered:
		var row: Dictionary = _bonuses.get(id, {})
		var kind: StringName = row.get("kind", &"")
		var ref: StringName = row.get("ref", &"")
		var value: float = _profile.pick_value(kind, ref)
		if _mode == &"scout" and kind == &"weapon":
			value += scout_bonus(ref, intel)
		if not excluded_prefix.is_empty() and String(id).begins_with(excluded_prefix):
			if value < low:
				fallback = id
				low = value
			continue
		if kind == &"effect" and ref in [MoveTable.OVERKILL, MoveBonus.OVERKILL_2]:
			var min_wave: float = row.get("min_wave", 3)
			if ref != carry_ref or wave < min_wave:
				continue
			if _profile.move_use < 1.0 and _moves_rng.randf() >= _profile.move_use:
				continue
			return id
		if value > high:
			best = id
			high = value
	return fallback if best == &"" else best


## The scout's extra value for weapon `ref`: counter_bonus when it answers the next boss on
## scout.face, plus armour_bonus when it answers the next wave's main robot from the front.
func scout_bonus(ref: StringName, intel: Dictionary) -> float:
	var s: Dictionary = _profile.scout()
	var boss: StringName = intel.get("boss", &"")
	var robot: StringName = intel.get("robot", &"")
	var face_text: String = s.get("face", "front")
	var face: StringName = StringName(face_text)
	var counter: float = s.get("counter_bonus", 0.0)
	var armour: float = s.get("armour_bonus", 0.0)
	var bonus: float = 0.0
	if boss != &"" and BossIntel.rate(boss, ref, face) == TypeHint.EFFECTIVE:
		bonus += counter
	if robot != &"" and BossIntel.rate(robot, ref, BossIntel.FRONT) == TypeHint.EFFECTIVE:
		bonus += armour
	return bonus


## wk 02 CL-10: a card's value to this picker (greedy value, plus the scout's bonus).
func card_value(id: StringName, intel: Dictionary) -> float:
	var row: Dictionary = _bonuses.get(id, {})
	var kind: StringName = row.get("kind", &"")
	var ref: StringName = row.get("ref", &"")
	var value: float = _profile.pick_value(kind, ref)
	if _mode == &"scout" and kind == &"weapon":
		value += scout_bonus(ref, intel)
	return value


## wk 02 CL-10: the weapon refs among `hand`'s cards.
func weapon_refs(hand: Array[StringName]) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in hand:
		var row: Dictionary = _bonuses.get(id, {})
		if str(row.get("kind", "")) == "weapon":
			out.append(StringName(str(row["ref"])))
	return out
