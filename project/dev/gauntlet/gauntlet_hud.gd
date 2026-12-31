class_name GauntletHud
extends CanvasLayer
## Screen-space meters. GuardMeter has reserved space even when guard has no sample.

const PAPER: Color = Ink.CREAM
const PLATE: Color = HudArt.INK
const ENGLISH: Translation = preload("res://data/loc/en.po")


class Meter:
	extends Range

	## Weekend lab: the share Rivet can still win back, drawn after the fill.
	var tail: float = 0.0:
		set(share):
			tail = share
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		max_value = 1.0
		step = 0.0
		@warning_ignore("return_value_discarded")
		value_changed.connect(func(_sample: float) -> void: queue_redraw())

	func _draw() -> void:
		var track: Rect2 = Rect2(Vector2.ZERO, size)
		draw_rect(track, PLATE)
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * ratio, size.y)), PAPER)
		if tail > 0.0:
			var lost: Vector2 = Vector2(size.x * minf(tail, 1.0 - ratio), size.y)
			draw_rect(Rect2(Vector2(size.x * ratio, 0.0), lost), PlayerGuardView.AMBER)
		draw_rect(track.grow(1.0), PAPER.darkened(0.45), false, 1.0)


var session: GauntletSession
var run: GauntletRun
var waves: GauntletWaves
var guard_meter: Meter = Meter.new()
## n45 end card: from his fall the wave and its clock stand as they stood.
var rests: bool = false
var _wave: Label
var _time: Label
var _hp: Meter = Meter.new()
var _health: Label


func _ready() -> void:
	name = &"GauntletHud"
	layer = RenderLayers.canvas(&"hud")
	var panel: ColorRect = preload("gauntlet_status.tscn").instantiate() as ColorRect
	add_child(panel)
	_wave = panel.get_node(^"Wave") as Label
	_time = panel.get_node(^"Time") as Label
	_health = panel.get_node(^"Health") as Label
	_meter(panel, _hp, 67, 9)
	_meter(panel, guard_meter, 81, 5)
	guard_meter.name = &"GuardMeter"
	guard_meter.hide()
	if session != null:  # n36 hudfx: enemy bars, damage numbers, the hit reaction
		OverclockHud.mount(self, session.stage.arena)
		CombatOverlays.mount_beside(self, session.stage)


func _process(_delta: float) -> void:
	var rivet: Fighter = session.stage.arena.rivet
	if not still():
		_clock()
	_health.text = tr("GAUNTLET__HEALTH").format(
		{"hp": mini(ceili(rivet.hp), roundi(rivet.max_hp)), "max_hp": roundi(rivet.max_hp)}
	)
	if run.purse != null:  # wk 02 CL-09: the run's scrap, on the row with room for it
		_health.text += "      " + tr("GAUNTLET__SCRAP").format({"scrap": run.purse.left()})
	_hp.value = clampf(rivet.hp / rivet.max_hp, 0.0, 1.0)
	var clock: Overclock = Overclock.of(session.stage.arena)
	_hp.tail = clock.reclaim.pool / rivet.max_hp if clock != null else 0.0
	var guard: PlayerGuard = session.pilot.guard
	if guard != null:
		set_guard_meter(guard.meter(), guard.broken())
	else:
		guard_meter.hide()


func still() -> bool:
	return rests and not run.alive


func _clock() -> void:
	var alive: int = waves.live_wave_count()
	var label_key: String = "GAUNTLET__WAVE_STACK" if alive > 1 else "GAUNTLET__WAVE"
	_wave.text = tr(label_key).format({"wave": run.wave, "alive": alive})
	var tick: int = session.stage.tick
	var left: float = waves.seconds_left(tick)
	_time.text = tr("GAUNTLET__TIMER").format({"seconds": "%.1f" % waves.wave_seconds(tick)})
	_time.self_modulate = PlayerGuardView.AMBER if left >= 0.0 and left <= 10.0 else PAPER


func set_guard_meter(fraction: float, broken: bool = false) -> void:
	guard_meter.show()
	guard_meter.value = clampf(fraction, 0.0, 1.0)
	guard_meter.modulate = Color.GRAY if broken else Color.WHITE


func _meter(parent: Control, bar: Meter, y: float, height_px: float) -> void:
	bar.position = Vector2(14, y)
	bar.size = Vector2(210, height_px)
	parent.add_child(bar)
