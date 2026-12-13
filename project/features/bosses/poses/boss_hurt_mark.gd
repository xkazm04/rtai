class_name BossHurtMark
extends RefCounted
## n39 bossart (render only): remembers, for one fight, when the counter-strike landed. The
## duel has no word for it under the duel stack (StanceTally.finished only fires for the shared
## finisher), so a view watches the two things it can see: the boss is open (BossHurt.opening)
## and his body's hurt tick moves. The first hit of an opening is its counter-strike; the hits
## after it are ordinary. Watched once a frame; never written to the fight.

## A hit this many ticks or fewer after the opening began is the blow that opened him.
const SAME_BLOW: int = 1

var counter_tick: int = BossHurt.NEVER
## The fight's stance, once its body view has handed it over (BossHurt.note); null: --stance
## off. Held weakly: the stance owns the fight, and a mark must never keep a fight alive.
var stance: BossStance:
	get:
		var ref: Variant = _stance.get_ref() if _stance != null else null
		if ref is BossStance:
			return ref
		return null
	set(value):
		_stance = weakref(value) if value != null else null
var _stance: WeakRef = null
var _hurt_seen: int = BossHurt.NEVER
var _open_was: int = BossHurt.NEVER
var _answered: int = BossHurt.NEVER
var _begun: bool = false


## Reads the fight for this frame; returns the tick of the last counter-strike (NEVER: none).
func watch(f: BossFight) -> int:
	var open: int = BossHurt.opening(f)
	var hurt: int = f.body.hurt_tick
	if _begun and hurt > _hurt_seen:
		var id: int = open if open > BossHurt.NEVER else _open_was
		if id > BossHurt.NEVER and id != _answered and hurt > id + SAME_BLOW:
			counter_tick = hurt
			_answered = id
	_begun = true
	_hurt_seen = hurt
	_open_was = open
	return counter_tick
