class_name KrumpEcho
extends RefCounted
## The second beat of Krump's backhand (krump.json `echo`): `after` ticks into the blow's active
## window the arm whips back through the same cone, wider. One told blow, two beats: a roll
## through the first beat ends inside the second (the roll's i-frames are over and no new roll is
## ready), so rolling everything at his back is answered. The raised guard takes it at no hp (a
## small drain: the first beat already paid its chip); a parry of the first beat cuts the blow
## short and cancels it, and a Rivet the first beat struck is not struck again (n37: one missed
## read is one quick blow, never two). Stepped by KrumpHook after the boss hook (it needs the
## arena's guard).

var table: KrumpTable
var landed: int = 0
var blocked: int = 0
var rolled: int = 0
var hp: float = 0.0
## The tick it last swept (views flash the wide cone).
var last_tick: int = -1000000


func _init(p_table: KrumpTable = KrumpTable.shipped()) -> void:
	table = p_table


## The wide cone of the second beat for `a` (the first beat's cone at reach_k its range).
func zone(a: BossAttack) -> BossAttack:
	var z: BossAttack = BossAttack.new()
	z.shape = BossAttack.Shape.CONE
	z.arc_deg = a.arc_deg
	z.range_m = a.range_m * table.echo_reach_k
	return z


## True while `f` runs the blow that has the second beat (its tell or its active window).
func live(f: BossFight) -> bool:
	var busy: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	return busy and f.attack != null and f.attack.id == table.echo_attack


## Once per tick after the fight stepped: lands the second beat on its tick. Returns the hp it took.
func step(arena: CombatArena, f: BossFight) -> float:
	if not live(f) or f.state != BossFight.State.ACTIVE or f.t != table.echo_after:
		return 0.0
	last_tick = f.now()
	if f.landed and f.brain != null:  # n37 duel: the first beat struck him, so no second
		return 0.0
	var r: Fighter = arena.rivet
	if not r.alive() or not BossZone.hits(zone(f.attack), f.origin, f.aim, r.pos, r.radius_m):
		return 0.0
	if not r.exposed:
		rolled += 1
		return 0.0
	var hit: float = table.echo_damage
	var g: PlayerGuard = arena.guard
	if g != null and g.faces(r, f.body.pos):
		g.strain(table.echo_guard_drain, true)
		blocked += 1
		return 0.0
	landed += 1
	arena.hit_dir = f.aim
	arena.hit_at = r.pos
	arena.damage(r, hit, f.body.id, StringName("boss_%s" % f.attack.id))
	hp += hit
	return hit


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(landed + blocked + rolled)
