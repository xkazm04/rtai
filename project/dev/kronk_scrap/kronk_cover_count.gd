class_name KronkCoverCount
extends RefCounted
## n45 kronk-scrap: for every tick of a Kronk fight, what is drawn over Rivet and over a cultist.
## From the places the views draw at, not from pixels: a chunk counts when its middle is within
## KronkGiveWay.TOUCH_M's half way of the figure and its print over the men is at least HALF.

const HALF: float = 0.5
## The magnet's disc and the claw's hand cover a figure whose middle line is this near (m).
const DISC_M: float = 1.4
const HAND_M: float = 0.9
## A chunk whose place is this near a man's hangs right before his body.
const FULL_M: float = 0.6

var total: Dictionary = {}
## This tick's words for Rivet.
var last: Array[String] = []
var _tick: int = -1
var _dropped: int = BossDefence.NEVER


func watch(view: KronkBodyView) -> void:
	if view == null or view.arena == null or view.fight == null or view.moves() == null:
		return
	var now: int = view.fight.now()
	if now == _tick or not view.arena.rivet.alive():
		return
	_tick = now
	last = []
	_add("ticks")
	_guard(view.fight)
	var rivet: Vector2 = view.arena.rivet.pos
	var fig: Vector4 = Vector4(rivet.x, rivet.y, KronkGiveWay.RIVET_M.x, KronkGiveWay.RIVET_M.y)
	_scrap(view, fig, "rivet")
	var m: Vector3 = KronkPoses.magnet(view.fight)
	if _near(fig, Vector2(m.x, m.y - m.z)) < DISC_M:
		_say("rivet_magnet_front" if m.y > rivet.y else "rivet_magnet_behind")
	var c: Vector3 = KronkPoses.claw(view.fight)
	if _near(fig, Vector2(c.x, c.y - c.z)) < HAND_M:
		_say("rivet_claw")
	if view.hides_rivet() >= HALF:
		_say("rivet_kronk")
	for f: BossFight in view.standing_adds():
		_add("cult_ticks")
		var man: Vector4 = Vector4(f.body.pos.x, f.body.pos.y, 0.0, 0.0)
		man.z = KronkGiveWay.CULT_M.x
		man.w = KronkGiveWay.CULT_M.y
		_scrap(view, man, "cult")


## Note 26: how often his guard comes up, drops (and in what state of his) and breaks.
func _guard(f: BossFight) -> void:
	if f.brain == null or f.brain.defence == null:
		return
	var d: BossDefence = f.brain.defence
	if d.raised == f.now():
		_add("guard_up")
	if d.released != _dropped:
		_dropped = d.released
		_add("guard_drops_%s" % BossDuelState.of(f))
	if f.state == BossFight.State.DOWN and f.t <= 1:
		_add("guard_broken")


## The scrap over `fig`, as it was drawn before (all of it over everybody) and with the switch.
func _scrap(view: KronkBodyView, fig: Vector4, who: String) -> void:
	var way: KronkGiveWay = view._seen.way
	var line: float = view.fight.body.pos.y
	var was: Dictionary[String, bool] = {}
	for i: int in view.moves().halo.list().size():
		var at: Vector2 = view.moves().halo.list()[i].pos
		var is_far: bool = at.y < line
		if is_far and (who == "rivet" or fig.y >= line):
			continue
		if KronkGiveWay.covers(at, fig) < HALF:
			continue
		if at.distance_to(Vector2(fig.x, fig.y)) < FULL_M:
			was["%s_scrap_full" % who] = true
		was["%s_scrap_%s" % [who, "wrong" if fig.y > at.y else "front"]] = true
		if way != null and i < way.over.size() and way.over[i] >= HALF:
			was["%s_scrap_left" % who] = true
	for key: String in was:
		_say(key)


static func _near(fig: Vector4, at: Vector2) -> float:
	return at.distance_to(Vector2(fig.x, clampf(at.y, fig.y - fig.w, fig.y - fig.z)))


func _say(key: String) -> void:
	last.append(key)
	_add(key)


func _add(key: String) -> void:
	var n: int = total.get(key, 0)
	total[key] = n + 1
