class_name DeathOwed
extends RefCounted
## n45 dead-stand: the dead stay down (render only). Not every kill lands as a hit
## (CombatArena.struck): the overkill card's jump and the ghosts' blows end a man through
## CombatArena.damage alone. ReactLink played such a man no death: he lay flat at once, and a wound
## still queued from the same tick then ran on the body, which knelt, stood and lay down again.
## This books every kill until a hit has told of it and hands the rest to ReactLink as deaths.

var rivet: Fighter
## victim id -> the death as ReactLink queues a hit.
var _owed: Dictionary[int, Array] = {}


func book(
	link: ReactLink, victim: Fighter, weapon: StringName, dir: Vector2, kind: StringName
) -> void:
	var line: Vector2 = way(victim, rivet, dir, weapon)
	_owed[victim.id] = [victim.id, line, true, blow(link, weapon, kind), false, weapon]


## A hit told of this death: it is queued already.
func paid(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_owed.erase(id)


## The frame's hits as they are to be played: no wound on a dead man, and every death still owed.
func settle(pending: Array[Array], hostiles: Array[Fighter]) -> Array[Array]:
	if pending.is_empty() and _owed.is_empty():
		return pending
	var dead: Dictionary[int, bool] = {}
	for h: Fighter in hostiles:
		if not h.alive():
			dead[h.id] = true
	var out: Array[Array] = []
	for hit: Array in pending:
		var id: int = hit[0]
		var lethal: bool = hit[2]
		if lethal or not dead.has(id):
			out.append(hit)
	for id: int in _owed:
		if dead.has(id):
			out.append(_owed[id])
	_owed.clear()
	return out


## The class of a blow nobody reported as a hit.
static func blow(link: ReactLink, weapon: StringName, kind: StringName) -> StringName:
	var ghost: StringName = link.pipe.table.ghost_wound(weapon)
	var cls: StringName = ghost if ghost != &"" else link.hit_class_of(weapon)
	return ReactLink.KILL_KIND_CLASS.get(kind, cls)


## The way a kill nobody reported as a hit throws its man: the card's jump knows its line, a
## ghost's blow goes out from Rivet (the arena still holds the last round's line).
static func way(victim: Fighter, from: Fighter, dir: Vector2, weapon: StringName) -> Vector2:
	if weapon == MoveTable.OVERKILL and dir != Vector2.ZERO:
		return dir
	var out: Vector2 = victim.pos - from.pos
	return out.normalized() if out.length() > 0.001 else -victim.facing


## Kills `rig` from the picture the man is seen in: one who lay or was still getting up goes down
## from there, on the spot, instead of starting on his feet again.
static func from_seen(
	pipe: DeathPipe, rig: CutRig, hit_class: StringName, dir: Vector2, weapon: StringName
) -> StringName:
	var r: HumanReact = HumanReact.on(rig)
	var down: bool = StreetKnockdown.down(rig)
	var lay: float = StreetKnockdown.fall_progress(r.progress()) if down else 0.0
	var at: Vector2 = r.last_carry
	var kind: StringName = pipe.kill(rig, hit_class, dir, weapon)
	if lay > 0.0 and r.dying:
		r.t = r.length * lay
		r.carry = 0.0
		r.lain = at
	return kind
