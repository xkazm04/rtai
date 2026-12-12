class_name BossDuelState
extends RefCounted
## n39 unify: what the duel is doing to the boss this tick, as one word a view or a sound can
## switch on, instead of digging through BossFight, BossTrack, BossDefence and each boss's own
## stagger. Read only: nothing here draws and nothing here changes the fight. It works with the
## stack off too (the words a layer would supply are then never returned).

## Between blows.
const IDLE: StringName = &"idle"
## A tell whose aim still follows Rivet: where he stands is where it will land.
const TRACKING: StringName = &"tracking"
## A tell whose aim and ring are fixed: the body's "move now".
const PLANTED: StringName = &"planted"
const STRIKING: StringName = &"striking"
## His blow landed or was blocked: an ordinary recovery, no window.
const RECOVERING: StringName = &"recovering"
## A window Rivet earned: the blow was parried or hit nothing, and the punish window or his
## reel is still open. Every hit wears his own stance here.
const STAGGERED: StringName = &"staggered"
## He pulled a swing Rivet had already left (BossTrack's check).
const CHECKED: StringName = &"checked"
## Down: his stance broke, or the shared opening after a perfect answer. A finisher is on.
const GUARD_BROKEN: StringName = &"guard_broken"
const DAZED: StringName = &"dazed"
const CHANGING: StringName = &"changing"
const DEFEATED: StringName = &"defeated"


static func of(f: BossFight) -> StringName:
	match f.state:
		BossFight.State.DEFEATED:
			return DEFEATED
		BossFight.State.TRANSITION:
			return CHANGING
		BossFight.State.DOWN:
			return GUARD_BROKEN
		BossFight.State.CHECK:
			return CHECKED
		BossFight.State.WINDUP:
			return PLANTED if f.locked else TRACKING
		BossFight.State.ACTIVE:
			return STRIKING
		BossFight.State.RECOVER:
			return STAGGERED if window_left(f) > 0 else RECOVERING
	return DAZED if f.dazed > 0 else IDLE


## A stream of hits glances off him right now (the shared brace). It overlays every word above
## but STAGGERED and GUARD_BROKEN: he can brace through his own tell.
static func braced(f: BossFight) -> bool:
	return f.brain != null and f.brain.defence != null and f.brain.defence.braced


## Ticks left of the window Rivet earned (the punish window plus what still holds his reel
## open), or of the time he lies down; 0 = no window.
static func window_left(f: BossFight) -> int:
	if f.state == BossFight.State.DOWN:
		return maxi(f.down_ticks - f.t, 0)
	var own: BossDefenceOwn = _own(f)
	if own == null or f.attack == null or not own.won or f.state != BossFight.State.RECOVER:
		return 0
	return maxi(f.attack.punish - f.t, 0) + own.held(f)


## Ticks since the last perfectly timed parry or roll that paid (the opening, or his own reel
## held longer); -1 = none yet. 0 on the tick of a perfect parry (a roll is judged a few ticks
## later, once the blow has missed): a view flashes while this is small.
static func perfect_age(f: BossFight) -> int:
	if f.brain == null or f.brain.defence == null:
		return -1
	var own: BossDefenceOwn = _own(f)
	var at: int = maxi(f.brain.defence.earned, own.perfect_at if own != null else BossDefence.NEVER)
	return f.now() - at if at > BossDefence.NEVER else -1


static func _own(f: BossFight) -> BossDefenceOwn:
	return f.brain.defence.own if f.brain != null and f.brain.defence != null else null
