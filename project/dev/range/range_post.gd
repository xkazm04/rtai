class_name RangePost
extends RefCounted
## n36 shooting range (dev only): one lane of the range. Its enemy kind, its post, the fighter
## standing there now, whether it shows Rivet its back, and the readout of the last hit and the
## last kill. Hits are noted as CombatArena reports them (wounded / kill_landed, before the hp
## changes) and settled once per tick from the hp actually lost, so a blocked or resisted hit reads
## what it really did.

## The readout's damage before any hit landed.
const NONE: float = -1.0
## A pause in the hits this long starts a new kill clock: the time to kill times one engagement,
## not a stray shot seconds before it.
const GAP_TICKS: int = 180

var kind: StringName
var at: Vector2
var fighter: Fighter
## True: the dummy turns its back to Rivet (rear plates), else it faces him.
var rear: bool = false
var died_tick: int = -1
var struck_tick: int = -1
## Readout: the last tick's hits on this dummy (summed), their weapon, type, read and side.
var last_damage: float = NONE
var last_weapon: StringName = &""
var last_type: StringName = DamageTypes.NONE
var last_rating: int = TypeHint.NORMAL
## FoeArmor-style bearing of the last hit: 1 = from the front, -1 = from behind.
var last_bearing: float = 1.0
## The last hit killed: its damage reads the hp it took, at least (hp stops at 0).
var last_lethal: bool = false
## Readout: the last kill's time from the first hit of its engagement (hits no more than
## GAP_TICKS apart) to its death (s), and that engagement's hit count.
var last_ttk_s: float = NONE
var last_kill_hits: int = 0
var life_first_hit: int = -1
var life_hits: int = 0
var _hp_seen: float = 0.0
var _pending: int = 0
var _pending_weapon: StringName = &""
var _pending_dir: Vector2 = Vector2.ZERO


func _init(p_kind: StringName, p_at: Vector2) -> void:
	kind = p_kind
	at = p_at


## A fresh fighter on the post (a new life: the kill clock restarts, the readout stays).
func stand(h: Fighter) -> void:
	fighter = h
	died_tick = -1
	struck_tick = -1
	life_first_hit = -1
	life_hits = 0
	_hp_seen = h.hp
	_pending = 0


## A hit reported for this post's fighter (before its hp changes).
func note(weapon: StringName, dir: Vector2) -> void:
	_pending += 1
	_pending_weapon = weapon
	_pending_dir = dir


## Folds this tick's hits into the readout; `rating` reads (fighter, weapon, dir) -> TypeHint.*.
## Returns true when the fighter died this tick.
func settle(tick: int, rating: Callable) -> bool:
	if fighter == null:
		return false
	var lost: float = maxf(_hp_seen - fighter.hp, 0.0)
	_hp_seen = fighter.hp
	if _pending > 0:
		last_damage = lost
		last_weapon = _pending_weapon
		last_type = DamageTypes.of_weapon(_pending_weapon)
		last_rating = rating.call(fighter, _pending_weapon, _pending_dir)
		var reach: float = _pending_dir.length()
		last_bearing = fighter.facing.dot(-_pending_dir / reach) if reach > 0.0 else 1.0
		if life_first_hit < 0 or tick - struck_tick > GAP_TICKS:
			life_first_hit = tick
			life_hits = 0
		struck_tick = tick
		last_lethal = not fighter.alive()
		life_hits += _pending
		_pending = 0
	if died_tick >= 0 or fighter.alive():
		return false
	died_tick = tick
	var first: int = life_first_hit if life_first_hit >= 0 else tick
	last_ttk_s = float(tick - first) * SimClock.TICK_DT
	last_kill_hits = life_hits
	return true


## True once the dead fighter has lain `delay` ticks (time to stand a fresh one).
func due(tick: int, delay: int) -> bool:
	return died_tick >= 0 and tick - died_tick >= delay
