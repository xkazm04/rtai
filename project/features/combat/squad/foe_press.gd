class_name FoePress
extends RefCounted
## n34 foes F1 ("AI is waiting to shoot too much"): ranged squad members press harder.
## A gun reloads on every tick, also while its holder moves or waits for a slot (before: the
## cooldown only counted on ticks the trigger could run), and a ranged foe's morale retreat is
## the squad's `ranged_panic_scale` of the panic. `--foe-press=off` restores both befores;
## `=on` forces both; unset keeps the squad table (`gun_reload`, `ranged_panic_scale`).

const FLAG: String = "--foe-press"
## The retreat share `=on` forces when the table keeps the full retreat.
const ON_PANIC_SCALE: float = 0.5


static func mode() -> String:
	return LaunchArgs.value(FLAG) if LaunchArgs.has(FLAG) else ""


## True when a gated member's cooldown still counts down this tick.
static func reload_always(roster: EnemyRoster) -> bool:
	var m: String = mode()
	if m == "off":
		return false
	return m == "on" or roster.gun_reload


## The fraction of the squad panic a ranged member retreats for.
static func panic_scale(roster: EnemyRoster) -> float:
	var m: String = mode()
	if m == "off":
		return 1.0
	if m == "on":
		return minf(roster.ranged_panic_scale, ON_PANIC_SCALE)
	return roster.ranged_panic_scale


## One gated tick: a burst in progress pauses (its rounds wait for the next open tick); with no
## burst waiting, the gun reloads while its holder moves or waits (when FoePress is on).
static func gate(h: Fighter, mind: SquadMind, roster: EnemyRoster) -> void:
	if h.burst_left > 0:
		mind.paused_rounds = h.burst_left
	h.burst_left = 0
	if mind.paused_rounds == 0 and h.cooldown > 0 and reload_always(roster):
		h.cooldown -= 1
