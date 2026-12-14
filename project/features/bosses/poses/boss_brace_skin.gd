class_name BossBraceSkin
extends Node
## n40 bossart (render only, `--bossart-n40`): the shared brace (unify's poise against a stream
## of hits, BossDuelState.braced) shows on the boss's BODY, not only as the small ink shield over
## his head: while it is up his whole body goes to dull iron, and every hit that glances off it
## rings: the body flashes hot cream for a few ticks and settles back to iron. A window Rivet
## earned (staggered, down) is never braced, so the iron never lies over an opening.
## It sets the modulate of the node(s) that draw his body (every part under them multiplies it),
## not the whole view: the scrap on the street, the crane's boom and the parry glints stay.

## The iron he turns to, and how far toward it (fills go dull and cool; the ink stays ink).
const IRON: Color = Color(0.5, 0.52, 0.56)
const IRON_K: float = 0.85
## Ticks to go to iron when the brace comes up and back when it drops.
const EASE_TICKS: float = 6.0
## A glance's ring: the flash colour, held RING_HOLD ticks, gone after RING_TICKS.
## Cool, so warm paint goes pale steel and not amber (amber is fire); his own hurt flash is warm.
const RING: Color = Color(1.5, 1.58, 1.8)
const RING_HOLD: int = 2
const RING_TICKS: int = 8

## Per boss, the view's members that draw his body; "" = the view's own drawing (self_modulate:
## Kronk's legs and trunk, King's car and cape).
const BODY: Dictionary[StringName, Array] = {
	&"kronk": [""],
	&"krump": ["_body"],
	&"servo": ["_rig"],
	&"torque": ["_cast", "_rig"],
	&"king": ["", "_rigs"],
}

var fight: BossFight = null
var body: CanvasItem = null
var _k: float = 0.0
var _tick: int = -1


static func mount(view: BossView) -> void:
	if not BossArtN40.on() or view == null or view.fight == null:
		return
	var skin: BossBraceSkin = BossBraceSkin.new()
	skin.fight = view.fight
	skin.body = view
	view.add_child(skin)


## Is the brace showing on him now (up, and he is not in a window Rivet earned)?
static func shown(f: BossFight) -> bool:
	if f == null or not BossDuelState.braced(f):
		return false
	var word: StringName = BossDuelState.of(f)
	return word != BossDuelState.STAGGERED and word != BossDuelState.GUARD_BROKEN


## 0..1 of the glance's ring now (1 for RING_HOLD ticks after a hit glanced off or the brace came
## up, then easing).
static func ring_k(f: BossFight) -> float:
	if f == null or f.brain == null or f.brain.defence == null:
		return 0.0
	var d: BossDefence = f.brain.defence
	var age: int = f.now() - maxi(d.glanced, d.raised)  # it rings as it comes up, too
	if age < 0 or age >= RING_TICKS:
		return 0.0
	if age < RING_HOLD:
		return 1.0
	return 1.0 - float(age - RING_HOLD) / float(RING_TICKS - RING_HOLD)


## The body's modulate for an iron share `k` and a ring share `ring`.
static func tint(k: float, ring: float) -> Color:
	var c: Color = Color.WHITE.lerp(IRON, IRON_K * clampf(k, 0.0, 1.0))
	return c.lerp(RING, clampf(ring, 0.0, 1.0))


func _process(_delta: float) -> void:
	if fight == null or body == null:
		return
	var now: int = fight.now()
	if now != _tick:  # a held frame (hit-stop) steps nothing
		var steps: int = 1 if _tick < 0 else clampi(now - _tick, 0, 10)
		_tick = now
		var goal: float = 1.0 if shown(fight) else 0.0
		_k = move_toward(_k, goal, float(steps) / EASE_TICKS)
	var ring: float = ring_k(fight) if _k > 0.0 else 0.0
	var c: Color = tint(_k, ring)
	for member: String in BODY.get(fight.spec.id, [""]):
		if member == "":
			body.self_modulate = c
			continue
		var part: Object = body.get(member)
		if part is CanvasItem:
			(part as CanvasItem).modulate = c
