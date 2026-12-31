class_name WreckBeats
extends RefCounted
## n39 impact: a robot's death goes on for a second after the killing hit, and each KIND dies its
## own way (fx_wreck_beats.json): the thug sags and lands with a thud, the gunner's gun spins
## down in slower and slower sputters, the shield robot drops its plate, the small new kinds
## short out in an uneven stutter. The death the weapon picked (RobotDeaths: cut, riddled,
## crumpled, burnt ...) draws the body; these beats are sparks, plating and a ground ring at the
## wreck, rows of fx_impact.json landed by ImpactFx when they fall due. Listens to
## CombatArena.kill_landed; every beat is a fixed function of the kill (victim id, tick): no RNG.
## View only. Humans bleed: not here. A boss's wreck has its own finishes: not here.
## The same clock leaves rubble where a blast went off (FightAreas.blasts, read as FightScorch
## reads it): the rocket's slabs fly and vanish in half a second; these pieces land and stay.

signal beat(kind: StringName, at: Vector2, dir: Vector2)

var arena: CombatArena
var table: WreckTable
## Beats still to land, in the order they were booked.
var due: Array[Due] = []
## Evidence: wrecks booked, by robot kind; blasts that left rubble.
var booked: Dictionary[StringName, int] = {}
var rubbled: int = 0
var _blast_seen: int = -1


class Due:
	extends RefCounted
	var tick: int
	var row: StringName
	var at: Vector2
	var dir: Vector2


static func attach(p_arena: CombatArena, p_table: WreckTable) -> WreckBeats:
	var w: WreckBeats = WreckBeats.new()
	w.arena = p_arena
	w.table = p_table
	@warning_ignore("return_value_discarded")
	p_arena.kill_landed.connect(w._on_kill)
	return w


## Lands every beat that has fallen due by tick `now` (ImpactFx calls it once a frame).
func step(now: int) -> void:
	_rubble()  # before the loop: a blast's rubble is booked like a beat
	var i: int = 0
	while i < due.size():
		if due[i].tick > now:
			i += 1
			continue
		var d: Due = due[i]
		due.remove_at(i)
		beat.emit(d.row, d.at, d.dir)


func _on_kill(
	v: Fighter, _weapon: StringName, dir: Vector2, _at: Vector2, kind: StringName
) -> void:
	if not v.machine or ClashKind.act_boss(v) or table.skip_kinds.has(kind):
		return
	var plan: Array[WreckTable.Beat] = table.plan(v.archetype)
	if plan.is_empty():
		return
	booked[v.archetype] = booked.get(v.archetype, 0) + 1
	var along: Vector2 = dir.normalized() if dir != Vector2.ZERO else Vector2.RIGHT
	for n: int in plan.size():
		if due.size() >= table.max_due:
			return
		var b: WreckTable.Beat = plan[n]
		var d: Due = Due.new()
		d.tick = arena.tick + b.at_ticks
		d.row = b.row
		d.at = v.pos + along * b.along_m + along.orthogonal() * b.side_m
		d.dir = Vector2.UP.rotated(sin(float(v.id * 7 + n * 13)) * 0.7)  # up, a little to a side
		due.append(d)


## Every blast since the last look that is a rocket's size (not a shard's pop, not a bottle's
## fire burst, not the nuke) leaves the table's rubble row where it went off.
func _rubble() -> void:
	var areas: FightAreas = arena.areas
	if areas == null or table.rubble_row == &"":
		return
	var newest: int = _blast_seen
	for i: int in mini(areas.blasts.size(), areas.blast_ticks.size()):
		var b: Vector3 = areas.blasts[i]
		var born: int = areas.blast_ticks[i]
		newest = maxi(newest, born)
		if born <= _blast_seen or b.z < table.rubble_min_m or b.z >= table.rubble_max_m:
			continue
		if WeaponFxArt.is_fire_burst(b, areas) or areas.stomps.has(b):
			continue
		rubbled += 1
		var d: Due = Due.new()
		d.tick = born + table.rubble_delay  # out of the burst's smoke, not on top of its core
		d.row = table.rubble_row
		d.at = Vector2(b.x, b.y)
		d.dir = Vector2.UP.rotated(float(born) * 0.9)
		due.append(d)
	_blast_seen = newest
