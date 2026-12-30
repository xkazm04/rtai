class_name TellTrack
extends RefCounted
## Follows one foe from tick to tick and says which still this tick is worth: "early", "mid" and
## "late" of a wind-up, "blow", "recovery". One number a wind-up, so the stills of one blow are
## known to belong together, and whether that blow came at all.

const EARLY_K: float = 0.25
const MID_K: float = 0.5
const LATE_LEFT: int = 4
## A wind-up shorter than this has no early and late to tell apart.
const SHORTEST: int = 12
const RECOVERY_AT: int = 20
## The clock may jump this far up inside one wind-up (a gun that waits for its lane).
const SLACK: int = 3
## A wind-up that ends with no more than this left has let its blow go.
const DUE: int = 3

static var _count: int = 0

var blow: int = -1  # the wind-up running or the last one
var total: int = 0
var landed: Dictionary[int, bool] = {}  # blow -> it came
var starts: PackedInt32Array = []
var _left: int = 0
var _was: TellState.Doing = TellState.Doing.QUIET
var _given: int = 0  # how many of early, mid, late this wind-up has given
var _over: int = -1  # the tick the last blow was over


func step(s: TellState, tick: int) -> StringName:
	var out: StringName = &""
	var tells: bool = s.doing == TellState.Doing.TELL
	if tells and (_was != TellState.Doing.TELL or s.left > _left + SLACK):
		_begin(s, tick)
	if tells:
		out = _part(s.left)
	elif s.doing == TellState.Doing.BLOW and _was != TellState.Doing.BLOW:
		out = &"blow"
	if _was == TellState.Doing.TELL and not tells and blow >= 0:
		landed[blow] = _left <= DUE and s.doing != TellState.Doing.OTHER
		if landed[blow] and s.doing == TellState.Doing.QUIET:  # a baton's blow is one tick long
			out = &"blow"
			_over = tick
	if _was == TellState.Doing.BLOW and s.doing == TellState.Doing.QUIET:
		_over = tick
	if s.doing == TellState.Doing.QUIET and _over >= 0 and tick - _over == RECOVERY_AT:
		out = &"recovery"
	elif s.doing != TellState.Doing.QUIET:
		_over = -1
	_was = s.doing
	_left = s.left
	return out


func _begin(s: TellState, tick: int) -> void:
	_count += 1
	blow = _count
	total = s.left
	_given = 0
	@warning_ignore("return_value_discarded")
	starts.append(tick)


func _part(left: int) -> StringName:
	if total < SHORTEST:
		return &""
	var gone: float = 1.0 - float(left) / float(total)
	if _given == 0 and gone >= EARLY_K:
		_given = 1
		return &"early"
	if _given == 1 and gone >= MID_K:
		_given = 2
		return &"mid"
	if _given == 2 and left <= LATE_LEFT:
		_given = 3
		return &"late"
	return &""
