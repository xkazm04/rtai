class_name Fighter
extends RefCounted
## One combatant as data (Rivet, a dock guard, the quartermaster): position in metres, hp, and
## the trigger state of the weapon in hand. Views draw it; nothing here is a node (SIM-03).

enum Kind { RIVET, GUARD, BOSS }

var id: int = 0
var kind: Kind = Kind.GUARD
## Production squad row. An untyped guard uses the contractor row.
var archetype: StringName = &""
var pos: Vector2 = Vector2.ZERO
var facing: Vector2 = Vector2.RIGHT
var hp: float = 1.0
var max_hp: float = 1.0
## wk03 CB-09 keep-alive (dev entries only, `--rivet-floor`): take() never leaves hp under this.
var hp_floor: float = 0.0
var radius_m: float = 0.45
## Minimum centre spacing for a city station partner; zero uses ordinary guard movement.
var station_spacing_m: float = 0.0
var pursuit: GuardPursuit
var weapon: StringName = &""
var cooldown: int = 0
var burst_left: int = 0
var burst_gap: int = 0
## Hits land only while exposed (the boss is in cover outside his vent window).
var exposed: bool = true
var hurt_tick: int = -1000000
## n15 hero: the line the last blow travelled (CombatArena.hit_dir at the hit; ZERO = unknown).
## Read by views only (the ghost recoil leans along it); not hashed.
var hurt_dir: Vector2 = Vector2.ZERO
## Lane gunplay (GuardTell): ticks of the readable tell left before a burst; 0 = none.
var tell_left: int = 0
## Production melee windup. Rigs start their strike clip on the first observed tick.
var swing_left: int = 0
var swing_tick: int = -1
## Lane ghost-powers: the share of every hit this fighter takes (Tonnage's plates: 0.3; 1 = none).
var damage_k: float = 1.0
## Lane n7-king (boss framework): an outside brain (BossFight, through BossHook) steps this
## fighter; CombatArena never moves it, and the arena's cop and robot rigs never draw it.
var brain_owned: bool = false
## The share of every push this body takes (Rivet's melee shove, a round's recoil, HitLink's
## knock): 1 = all of it, as always; a boss bigger than Rivet takes less under --boss-brain (n38:
## BossBody, data/tables/boss_body.json).
var shove_k: float = 1.0
## Lane n7-king: the bodies.json class Rivet meets this fighter as (ArenaBodies); empty = a person.
var body_class: StringName = &""
## Lane n7-servo: a machine that is not the boss (Servo's drones): its death is a robot's (sparks
## and oil, never a human signature kill). Kind stays GUARD for every other rule.
var machine: bool = false


static func make(p_kind: Kind, p_id: int, at: Vector2, hp_max: float) -> Fighter:
	var f: Fighter = Fighter.new()
	f.kind = p_kind
	f.id = p_id
	f.pos = at
	f.hp = hp_max
	f.max_hp = hp_max
	return f


func alive() -> bool:
	return hp > 0.0


## Takes `amount` of hp on `tick`, the blow travelling along `dir` (CombatArena.damage).
func take(amount: float, tick: int, dir: Vector2) -> void:
	hp = maxf(hp - amount, hp_floor)
	hurt_tick = tick
	hurt_dir = dir


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(id)
	out.put_float(pos.x)
	out.put_float(pos.y)
	out.put_float(hp)
	out.put_32(cooldown)
