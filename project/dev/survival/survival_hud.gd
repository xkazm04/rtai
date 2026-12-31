class_name SurvivalHud
extends GauntletHud
## n45 survival-look: the yard's panel says what a player asks of it at a glance: which wave, how
## many are left, and which bar is which. The clock of the wave stands there only when it runs out.

const BOX: Vector2 = Vector2(330, 104)
const PAD: float = 14.0
const BAR_X: float = 92.0
const HURRY_S: float = 10.0

var _guard: Label


func _ready() -> void:
	super()
	rests = true
	var panel: Control = _wave.get_parent() as Control
	panel.size = BOX
	_place(_wave, Vector2(PAD, 2), 30)
	_place(_time, Vector2(BOX.x * 0.5, 10), 20)
	_time.size = Vector2(BOX.x * 0.5 - PAD, 28)
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_place(_health, Vector2(PAD, 45), 17)
	_guard = _health.duplicate() as Label
	_guard.text = tr("SURVIVAL__GUARD")
	panel.add_child(_guard)
	_guard.position.y = 72
	_bar(_hp, 48, 18)
	_bar(guard_meter, 80, 9)


func _process(_delta: float) -> void:
	super(0.0)
	var yard: SurvivalWaves = waves as SurvivalWaves
	_health.text = tr("SURVIVAL__HEALTH")
	_guard.visible = guard_meter.visible
	if still():
		return
	var left: float = waves.seconds_left(session.stage.tick)
	var hurry: bool = left >= 0.0 and left <= HURRY_S
	if waves.done:
		_time.text = ""
	elif yard.resting():
		_wave.text = tr("SURVIVAL__BREATHER")
		_time.text = ""
	else:
		_wave.text = tr("GAUNTLET__WAVE").format({"wave": run.wave})
		var key: String = "SURVIVAL__NEXT_IN" if hurry else "SURVIVAL__LEFT"
		_time.text = tr(key).format({"seconds": ceili(left), "count": yard.foes_left()})
	if run.purse != null:
		_time.text += "   " + tr("GAUNTLET__SCRAP").format({"scrap": run.purse.left()})


static func _place(label: Label, at: Vector2, size_px: int) -> void:
	label.position = at
	label.add_theme_font_size_override(&"font_size", size_px)


static func _bar(bar: Meter, y: float, height_px: float) -> void:
	bar.position = Vector2(BAR_X, y)
	bar.size = Vector2(BOX.x - BAR_X - PAD, height_px)
