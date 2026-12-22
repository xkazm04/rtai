class_name SquadShout
extends RefCounted
## n43 hunters: the one line the squad is calling out now, and whose head it stands over. A plan
## is told by the man who gives it, the loss by the searcher nearest where he vanished, the find by
## the man who sees him. One line at a time (GAP_TICKS): a squad that talks all the time says
## nothing. The sim writes it; SquadShoutView letters it.

const SHOW_TICKS: int = 84
const GAP_TICKS: int = 150
const LOST: StringName = &"SQUAD__LOST"
const FOUND: StringName = &"SQUAD__FOUND"
const HEARD: StringName = &"SQUAD__HEARD"
## FLUSH is not here: nobody went when it was called (n43 journal 06:00), so nobody calls it.
const PLANS: Dictionary[StringName, StringName] = {
	&"behind": &"SQUAD__BEHIND",
	&"cut_off": &"SQUAD__CUT_OFF",
	&"give": &"SQUAD__GIVE",
}

var key: StringName = &""
var who: int = -1
var since: int = -1000
var said: int = 0
var _losses: int = 0
var _finds: int = 0
var _heard: int = 0


## An order overrides a remark; a remark waits for the gap.
func say(id: int, line: StringName, tick: int, order: bool = false) -> void:
	if id < 0 or (not order and tick - since < GAP_TICKS):
		return
	key = line
	who = id
	since = tick
	said += 1


## Once per tick: what the memory learned since the last one.
func note(pit: EnemyPit, knows: SquadMemory) -> void:
	if knows.finds > _finds:
		say(knows.finder, FOUND, pit.tick)
	elif knows.losses > _losses:
		say(_nearest(pit, knows.spot), LOST, pit.tick)
	elif knows.heard > _heard and knows.how == SquadMemory.How.HEARD:
		say(_nearest(pit, knows.spot), HEARD, pit.tick)
	_finds = knows.finds
	_losses = knows.losses
	_heard = knows.heard


func live(tick: int) -> bool:
	return key != &"" and tick >= since and tick - since < SHOW_TICKS


## Only people talk: machines search without a word.
static func _nearest(pit: EnemyPit, at: Vector2) -> int:
	var best: EnemyAgent = null
	for e: EnemyAgent in pit.agents:
		if not talks(e):
			continue
		if best == null or e.pos.distance_to(at) < best.pos.distance_to(at):
			best = e
	return best.id if best != null else -1


static func talks(e: EnemyAgent) -> bool:
	return e.alive() and e.arch.body == &"human"
