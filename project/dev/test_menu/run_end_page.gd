class_name RunEndPage
extends MenuPage
## n45: how a run in the yard or on the street ended, in a player's words: who brought Rivet down
## and in which wave, how long he stood, what he had taken; then again with one key. Again brings
## new waves; the same ones are the second button.

signal again_pressed
signal same_pressed
signal back_pressed

## A key still pressed from the fight does not press the card (s).
const DEAF_S: float = 0.5
## A blast stands in the run's result by its own name: whose it is.
const BLASTS: Dictionary[StringName, StringName] = {
	&"lob": &"lobber",
	&"rocket": &"rocket_trooper",
	&"stomp": &"war_machine",
	&"war_cannon": &"war_machine",
}

var lines: PackedStringArray = []
var _again: Button
var _open_ms: int = 0


func _init(result: Dictionary) -> void:
	super(&"run_end")
	@warning_ignore_start("return_value_discarded")
	add_title(Loc.t(&"RESULTS__DIED" if result.has("death") else &"RESULTS__DONE"))
	lines = describe(result)
	for i: int in lines.size():
		var row: Label = UiTheme.label(lines[i], UiTheme.HEADING_PX if i == 0 else UiTheme.ROW_PX)
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.custom_minimum_size.x = 460
		column.add_child(row)
	_again = add_button(Loc.t(&"SURVIVAL__END_AGAIN"), again_pressed.emit)
	add_button(Loc.t(&"SURVIVAL__END_SAME"), same_pressed.emit)
	add_button(Loc.t(&"MENU__BACK_TO_TEST_MENU"), back_pressed.emit)
	@warning_ignore_restore("return_value_discarded")
	column.add_child(FooterHints.new())
	_open_ms = Time.get_ticks_msec()


func first_focus() -> Control:
	return _again


func cancel() -> void:
	back_pressed.emit()


func _input(event: InputEvent) -> void:
	if Time.get_ticks_msec() - _open_ms < DEAF_S * 1000.0 and event.is_pressed():
		get_viewport().set_input_as_handled()


static func describe(result: Dictionary) -> PackedStringArray:
	var out: Array[String] = []
	var waves: Array = result.get("waves", [])
	var death: Dictionary = result.get("death", {})
	if not death.is_empty():
		var wave: float = death.get("wave", 0)
		out.append(_felled(int(wave), killer(str(death.get("by", "")))))
	var cleared: int = 0
	for wave: Dictionary in waves:
		cleared += int(wave.has("seconds"))  # only a cleared wave has them
	var stood: float = result.get("stood_s", 0.0)
	out.append(_stood(roundi(stood), cleared, not death.is_empty()))
	var scrap: int = result.get("scrap", 0)
	if scrap > 0:
		out.append(Loc.t(&"GAUNTLET__END_SCRAP", {"scrap": scrap}))
	var taken: Array[String] = []
	for pick: Dictionary in result.get("picks", []):
		taken.append(card(StringName(str(pick.get("taken", "")))))
	if not taken.is_empty():
		out.append(Loc.t(&"SURVIVAL__END_TAKEN", {"cards": ", ".join(taken)}))
	return PackedStringArray(out.filter(func(line: String) -> bool: return line != ""))


## Before the first wave there is no number to name.
static func _felled(wave: int, by: String) -> String:
	if by == "":
		return Loc.t(&"SURVIVAL__END_WAVE", {"wave": wave}) if wave > 0 else ""
	var key: StringName = &"SURVIVAL__END_BY" if wave > 0 else &"SURVIVAL__END_BY_ONLY"
	return Loc.t(key, {"by": by, "wave": wave})


## The time runs from the first wave to his fall; "" when it would say nothing.
static func _stood(seconds: int, cleared: int, fell: bool) -> String:
	if seconds <= 0:
		return ""
	@warning_ignore("integer_division")
	var time: String = "%d:%02d" % [seconds / 60, seconds % 60]
	var words: Dictionary = {"waves": cleared, "time": time}
	if not fell:
		return Loc.t(&"SURVIVAL__END_CLEARED", words)
	return Loc.t(&"SURVIVAL__END_STOOD" if cleared == 0 else &"SURVIVAL__END_STOOD_CLEARED", words)


## The name of what felled him; "" when the run does not know.
static func killer(by: String) -> String:
	var whose: StringName = BLASTS.get(StringName(by), StringName(by))
	var id: String = String(whose)
	var kind: String = Loc.resolve(StringName("RANGE__KIND__" + id.to_upper()), "")
	if kind != "":
		return kind
	var weapon: String = Loc.resolve(StringName("GAUNTLET__WEAPON__" + id.to_upper()), "")
	if weapon != "":
		return weapon
	return Loc.resolve(StringName("GAUNTLET__END_BY__" + id.to_upper()), "")


## A card as its face names it: "Katana", "+10 % Speed".
static func card(id: StringName) -> String:
	var table: DataTable = DataTable.open(GauntletDraw.TABLE, GauntletDraw.SCHEMA)
	for row: Dictionary in table.array(table.raw, "rows"):
		if StringName(str(row["id"])) != id:
			continue
		var key: String = "GAUNTLET__%s__%s" % [row["kind"], row["ref"]]
		var title: String = Loc.t(StringName(key.to_upper()))
		if row["kind"] != "stat":
			return title
		var k: float = row["k"]
		return "%s %s" % [Loc.t(&"GAUNTLET__GAIN", {"percent": roundi((k - 1.0) * 100.0)}), title]
	return String(id)
