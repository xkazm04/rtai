class_name BossRecallView
extends BossTaunt
## The line of BossRecall on BossTaunt's paper strip, under the boss bar, for SHOW_S. Render only.

const SHOW_S: float = 3.0
## n45 bar-clear: how far his words move up while the bar is thin (their tail ends under it).
const STRIP_Y: float = -30.0

var recall: BossRecall = null
var _seen: int = 0
var _left_s: float = 0.0


## Under `bar`, or nothing without a mind.
static func mount(bar: BossBar) -> void:
	var m: BossMind = BossMind.of(bar.fight)
	if m == null:
		return
	var v: BossRecallView = BossRecallView.new()
	v.recall = m.recall
	bar.add_child(v)
	v.position.y = bar.deeper


func step(dt: float) -> void:
	if recall.said > _seen:
		_seen = recall.said
		_left_s = SHOW_S
		words = Loc.t(recall.line)
	var bar: BossBar = get_parent() as BossBar
	if bar != null and bar.clear != null:  # n45: his words go up with the paper
		position.y = lerpf(bar.deeper, STRIP_Y, bar.thin())
	_left_s -= dt
	if _left_s <= 0.0:
		words = ""
	super(dt)
