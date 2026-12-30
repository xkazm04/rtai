class_name UnseenMan
extends RefCounted
## n45 unseen-blow (dev): one foe as the counter remembers him (UnseenWatch): the last KEEP ticks of
## what he did and how much of him was to be seen, and when he let go of a blow or a round.

## 0.4 s.
const LOOK: int = 24
const KEEP: int = 240
## Fewer ticks of wind-up than this nobody sees (0.1 s).
const DRAWN: int = 6


class Moment:
	var tick: int
	var tells: bool
	var strikes: bool
	var seen: UnseenSight.Seen


var kind: StringName
var past: Array[Moment] = []
var struck: Array[int] = []  # the ticks he let go of a blow or a round
var was_left: int = 0


## His raised arm was hidden for most of the look before `tick`.
func arm_hidden(tick: int) -> bool:
	var looks: int = 0
	var hid: int = 0
	for one: Moment in past:
		if one.tick > tick - LOOK:
			looks += 1
			hid += int(one.seen.arm <= 0.5)
	return hid * 2 > looks


## Was his arm raised before, and was that to be seen? (The last wind-up up to `at`.)
func tell(at: int) -> String:
	var told: int = 0
	var open: int = 0
	for one: Moment in past:
		if one.tells and one.tick <= at and one.tick > at - 2 * LOOK:
			told += 1
			open += int(one.seen.open() > 0.5)
	if told < DRAWN:
		return "snaps at a roll" if kind == &"snapper" else "no wind-up"
	return "seen" if open * 2 >= told else "wind-up hidden"


## What he did before it: how long ago his arm went up last, and his rounds.
func before(at: int, tick: int) -> String:
	var last: int = -1
	var how: int = 0
	for one: Moment in past:
		if one.tells and one.tick <= at:
			how = how + 1 if one.tick == last + 1 else 1
			last = one.tick
	var rounds: Array[int] = []
	for t: int in struck:
		if t > at - KEEP:
			rounds.append(t - at)
	var told: Array = [tick - at, at - last if last >= 0 else -1, how, rounds]
	return "; let go %d ago, arm up till %d before that for %d ticks, his rounds %s" % told
