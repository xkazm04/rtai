extends "res://dev/n40_roam/roam_probe.gd"
## n45 card-steady (dev): roam_probe's foot chase, counting how the city health card turns solid
## and see-through: the old rule (HudSee on every clear point, every tick) beside what HudVitals
## does, on the same run. One `card-end:` line at the end; `card:` lines name each change of the
## card with its tick and what is drawn under it.
## Usage: node tools/dev/run.mjs project/dev/n40_roam/card_probe.tscn --fixed-fps=60 --
##   --seed=1 --roam-take=chase --roam-seconds=60 --roam-fight=on --roam-health-n45=on

const SHORT_TICKS: int = 60

var _vitals: HudVitals = null
var _old_a: float = 1.0
var _sampled: int = -1
var _shown: int = 0
## Ticks Rivet was drawn under the card while it was still more than half solid.
var _hidden: int = 0
var _tracks: Dictionary[String, Dictionary] = {}


## The view (and so the card) is only built when the World draws: the bench's World does headless.
func _prepare(main: Node) -> void:
	get_window().content_scale_size = Vector2i(1422, 800)  # what a 16:9 window shows
	get_window().size = Vector2i(1280, 720)
	main.get_node("World").set_script(load("res://dev/bench/bench_world.gd"))


func _process(_delta: float) -> void:
	var last: bool = _tick >= 0 and _tick + 1 >= _end_tick
	super._process(0.0)  # roam_probe steps on the clock's tick
	if _vitals == null:
		_vitals = find_child("HudVitals", true, false) as HudVitals
	if _vitals == null or _sampled < 0 and _tick < 0:
		return
	var now: int = _world.context().clock.tick()
	if now != _sampled and now <= _end_tick:
		_sampled = now
		_sample()
	if last or now == _end_tick:
		_report()


func _sample() -> void:
	var rest: Rect2 = VitalsCard.rect(_vitals.get_viewport_rect().size.y)
	var covered: bool = HudSee.covers(rest, _points())
	_old_a = HudSee.step(_old_a, covered, SimClock.TICK_DT)
	if _vitals.presence <= 0.0:
		_old_a = 1.0
		for t: Dictionary in _tracks.values():
			t["see"] = false
			t["since"] = -1
		return
	_shown += 1
	_follow("old", _old_a)
	_follow("now", _vitals.see.alpha)
	var me: Rect2 = BossBarClear.body_rect(_world_px(), _stage.arena.rivet.pos, 2.2, 1.1)
	if me.intersects(rest) and _vitals.see.alpha > 0.65:
		_hidden += 1


## One card's alpha this tick: a change is the moment it turns the other way.
func _follow(key: String, a: float) -> void:
	if not _tracks.has(key):
		_tracks[key] = {"a": 1.0, "see": false, "since": -1, "flips": 0, "short": 0, "see_t": 0}
	var t: Dictionary = _tracks[key]
	var was: float = t["a"]
	t["a"] = a
	if a < 0.999:
		t["see_t"] += 1
	var see: bool = t["see"]
	if (a < was and not see) or (a > was and see):
		t["see"] = not see
		t["flips"] += 1
		var since: int = t["since"]
		if since >= 0 and _sampled - since < SHORT_TICKS:
			t["short"] += 1
		t["since"] = _sampled
		if key == "now" or _args.text("--roam-parry", "off") == "old":
			Log.info("card", "card: %s %s tick %d, %s" % [key, not see, _sampled, _under()])


## What is drawn under the card now, by kind.
func _under() -> String:
	var rest: Rect2 = VitalsCard.rect(_vitals.get_viewport_rect().size.y).grow(HudSee.PAD_PX)
	var points: PackedVector2Array = _points()
	var alive: int = _stage.arena.hostiles.filter(func(h: Fighter) -> bool: return h.alive()).size()
	var out: PackedStringArray = []
	for i: int in points.size():
		if rest.has_point(points[i]):
			var kind: String = "rivet" if i == 0 else ("foe" if i <= alive else "patrol")
			@warning_ignore("return_value_discarded")
			out.append("%s@%s" % [kind, Vector2i(points[i])])
	var r: Vector2 = _stage.arena.rivet.pos
	for h: Fighter in _stage.arena.hostiles:
		var body: Rect2 = BossBarClear.body_rect(_world_px(), h.pos, 2.2, 1.1)
		if h.alive() and body.intersects(rest):
			@warning_ignore("return_value_discarded")
			out.append("drawn:%.0fm swing %d" % [h.pos.distance_to(r), h.swing_left])
	return ",".join(out)


func _view() -> CollectCallView:
	return _vitals.get_parent().get_parent() as CollectCallView


## The points the card answered before (the HUD corners' still do).
func _points() -> PackedVector2Array:
	return _view().hud_view.state.clear_px


func _world_px() -> Transform2D:
	var canvas: Transform2D = _view().cast_view.get_global_transform_with_canvas()
	return canvas.scaled_local(Vector2.ONE * Ink.PX_PER_M)


func _report() -> void:
	var out: Dictionary = {"shown_s": snappedf(_shown * SimClock.TICK_DT, 0.1), "hidden": _hidden}
	for key: String in _tracks:
		var t: Dictionary = _tracks[key]
		var see_t: int = t["see_t"]
		out[key] = [t["flips"], t["short"], snappedf(see_t * SimClock.TICK_DT, 0.1)]
	Log.info("card", "card-end: %s" % JSON.stringify(out))
