class_name FoeRunGun
extends RefCounted
## `--foe-run-gun=on` (default off = today's FoeGait): a ranged foe in TRAVEL may shoot. It turns
## its gun to Rivet (an aim offset of up to spread_deg, redrawn every half second),
## and a new burst starts no sooner than interval_k x the gun's cooldown after the last.
## A foe that Rivet closes inside danger_m gets one `turn_s` FIGHT window (turn and fire) before
## the urgent run, re-armed after `turn_rearm_s`. Not while panicking.
## All numbers: enemies.json squad.run_gun.

const FLAG: String = "--foe-run-gun"
const AIM_HOLD_TICKS: int = 30

var enabled: bool = false
var interval_k: float = 2.0
var spread_rad: float = 0.0
var turn_ticks: int = 0
var turn_rearm_ticks: int = 0


static func shipped() -> FoeRunGun:
	return from_table(LaunchArgs.value(FLAG) == "on")


## The enemies.json numbers; `on` false is the inert default (every gate reads `enabled`).
static func from_table(on: bool) -> FoeRunGun:
	var r: FoeRunGun = FoeRunGun.new()
	r.enabled = on
	if not on:
		return r
	var t: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	var row: Dictionary = t.object(t.object(t.raw, "squad"), "run_gun")
	r.interval_k = t.num(row, "interval_k")
	r.spread_rad = deg_to_rad(t.num(row, "spread_deg"))
	r.turn_ticks = CombatTuning.ticks(t.num(row, "turn_s"))
	r.turn_rearm_ticks = CombatTuning.ticks(t.num(row, "turn_rearm_s"))
	return r


## TRAVEL (not a morale break) with a line to Rivet: the gun may fire.
func running(e: EnemyAgent) -> bool:
	return enabled and e.gait.mode == FoeGait.Mode.TRAVEL and not e.gait.panic and e.sees


## True while a short FIGHT window holds off the urgent run (opens at most once per rearm).
func turn_window(g: FoeGait, tick: int) -> bool:
	if not enabled or turn_ticks <= 0:
		return false
	if tick < g.turn_until:
		return true
	if tick < g.turn_rearm:
		return false
	g.turn_until = tick + turn_ticks
	g.turn_rearm = tick + turn_ticks + turn_rearm_ticks
	return true


## Turn the run toward Rivet when this foe will shoot: the line to him, off by the accuracy penalty.
func aim_line(e: EnemyAgent, pit: EnemyPit) -> void:
	if not (running(e) and e.token and e.has_shot_at(pit.rivet_pos)):
		return
	e.gait.run_aim_tick = pit.tick
	var h: int = (e.id * 73856093) ^ ((pit.tick / AIM_HOLD_TICKS) * 19349663)
	var unit: float = float(absi(h) % 2001) / 1000.0 - 1.0
	e.facing = (pit.rivet_pos - e.pos).normalized().rotated(unit * spread_rad)


## A burst that starts while running sets the next start `interval_k` x its cooldown later.
func note(mind: SquadMind, h: Fighter, tick: int) -> void:
	var g: FoeGait = mind.agent.gait
	if enabled and h.cooldown > g.cooldown_seen and running(mind.agent):
		g.run_hold_until = tick + roundi(h.cooldown * interval_k)
	g.cooldown_seen = h.cooldown


## The fire gate in TRAVEL: a burst in progress finishes, a new one waits out the interval.
func may_fire(e: EnemyAgent, h: Fighter, tick: int) -> bool:
	if not running(e):
		return false
	return tick >= e.gait.run_hold_until or (h != null and h.burst_left > 0)
