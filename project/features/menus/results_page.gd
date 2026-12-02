class_name ResultsPage
extends MenuPage
## The run-end card (UX-03) from a `gtai.gauntlet-run/1` result (GauntletRun.to_result): the
## seed, the wave reached, the death (wave and killer) or the cap, the picks made and the seconds
## per wave when the waves carry them. Area 02 adds its own lines (score, cash, unlocks) through
## `extra_rows`: a Callable taking the result and returning an Array of Strings. Retry replays the
## same seed, Next seed the one after, Back returns to the menu; ui_cancel is Back.

signal retry_pressed
signal next_pressed
signal back_pressed
## 02 CL-13: the host shows a Workshop row by connecting this before push (dev builds).
signal workshop_pressed

## Area 02's hook: func(result: Dictionary) -> Array (lines); unset = none.
static var extra_rows: Callable = Callable()

var retry_button: Button
var lines: PackedStringArray = []


func _init(result: Dictionary, mode_name: String = "", workshop: bool = false) -> void:
	super(&"results")
	var dead: bool = result.has("death")
	@warning_ignore_start("return_value_discarded")
	add_title(Loc.t(&"RESULTS__DIED" if dead else &"RESULTS__DONE"))
	lines = describe(result, mode_name)
	for line: String in lines:
		column.add_child(UiTheme.label(line, UiTheme.ROW_PX))
	retry_button = add_button(Loc.t(&"RESULTS__RETRY"), retry_pressed.emit)
	add_button(Loc.t(&"RESULTS__NEXT_SEED"), next_pressed.emit)
	if workshop:
		add_button(Loc.t(&"MENU__WORKSHOP"), workshop_pressed.emit)
	add_button(Loc.t(&"MENU__BACK_TO_TEST_MENU"), back_pressed.emit)
	@warning_ignore_restore("return_value_discarded")
	column.add_child(FooterHints.new())


func first_focus() -> Control:
	return retry_button


func cancel() -> void:
	back_pressed.emit()


## The card's text lines for `result` (tests read them; no layout).
static func describe(result: Dictionary, mode_name: String = "") -> PackedStringArray:
	var out: Array[String] = []
	if mode_name != "":
		out.append(mode_name)
	var seed_n: float = result.get("seed", 0)
	var reached: float = result.get("wave_reached", 0)
	out.append(Loc.t(&"RESULTS__SEED", {"seed": int(seed_n)}))
	out.append(Loc.t(&"RESULTS__WAVE", {"wave": int(reached)}))
	if result.has("death"):
		var death: Dictionary = result["death"]
		var by: String = str(death.get("by", "unknown"))
		var killer: String = Loc.resolve(
			StringName("ENEMY__" + by.to_upper()), by.replace("_", " ")
		)
		var at: float = death.get("wave", 0)
		out.append(Loc.t(&"RESULTS__DEATH", {"wave": int(at), "by": killer}))
	if result.get("capped", false):
		out.append(Loc.t(&"RESULTS__CAPPED"))
	var picks: Array = result.get("picks", [])
	if not picks.is_empty():
		out.append(Loc.t(&"RESULTS__PICKS", {"picks": ", ".join(pick_names(picks))}))
	var waves: Array = result.get("waves", [])
	var secs: PackedStringArray = wave_seconds(waves)
	if not secs.is_empty():
		out.append(Loc.t(&"RESULTS__WAVE_TIMES", {"times": " / ".join(secs)}))
	if extra_rows.is_valid():
		for line: Variant in extra_rows.call(result):
			out.append(str(line))
	return PackedStringArray(out)


static func pick_names(picks: Array) -> PackedStringArray:
	var out: Array[String] = []
	for p: Variant in picks:
		var d: Dictionary = p if p is Dictionary else {}
		out.append(str(d.get("taken", d.get("id", "?"))).replace("_", " "))
	return PackedStringArray(out)


## "34 s" per wave that carries a `seconds` (or `ticks`) counter.
static func wave_seconds(waves: Array) -> PackedStringArray:
	var out: Array[String] = []
	for w: Variant in waves:
		var d: Dictionary = w if w is Dictionary else {}
		if d.has("seconds"):
			var s: float = d["seconds"]
			out.append("%d s" % roundi(s))
		elif d.has("ticks"):
			var t: float = d["ticks"]
			out.append("%d s" % roundi(t / float(SimClock.TICK_RATE)))
	return PackedStringArray(out)
