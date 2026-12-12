class_name RangeDummies
extends ArenaHook
## n36 shooting range (dev only): every enemies.json kind standing on its own post, the humans in
## a row north of the yard's centre and the robots in a row south of it (Rivet starts between
## them; both rows stay inside the 14 m full-rig bubble, CharacterRigs.RADIUS_M), facing Rivet
## (or showing him its back: `rear`), never moving or firing (RangeSquad). A dead dummy lies
## RESPAWN_TICKS, then a fresh one stands on the post; its corpse is cleared CORPSE_TICKS after
## the death. Reactions, deaths, sparks and plates are the game's:
## the dummies are the squad's own members. Each post keeps the readout (RangePost).

## The rows' distance from the centre line (humans at -ROW_Y_M, robots at +ROW_Y_M).
const ROW_Y_M: float = 6.5
const SPACING_M: float = 3.0
## Extra room on each side of the big kinds' posts.
const WIDE: Dictionary[StringName, float] = {&"war_machine": 1.2, &"shield_robot": 0.4}
const RESPAWN_TICKS: int = 150
const CORPSE_TICKS: int = 360
## No turning for this long after a hit: the reaction plays out where it was struck.
const SETTLE_TICKS: int = 45
const TURN_RAD: float = 0.12
const AIM_COS: float = 0.574
const AIM_M: float = 24.0
const CLOSE_M: float = 2.5

var posts: Array[RangePost] = []
var arena: CombatArena
## UX-11: the machine read-out (null = none).
var read_log: RangeLog = null
var _corpses: Dictionary[Fighter, int] = {}


## The kinds in post order: humans, then robots, each in enemies.json order.
static func kinds(roster: EnemyRoster) -> Array[StringName]:
	var humans: Array[StringName] = []
	humans.append_array(of_body(roster, false))
	humans.append_array(of_body(roster, true))
	return humans


static func of_body(roster: EnemyRoster, robot: bool) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in roster.archetypes:
		if NewFoes.is_kind(id) and not NewFoes.on():
			continue  # n39 foes: on the range only with --new-foes (the row stays in the rig bubble)
		if (roster.archetypes[id].body == &"robot") == robot:
			out.append(id)
	return out


## The posts of kinds(roster), in its order: the humans' row north, the robots' row south.
static func spots(roster: EnemyRoster) -> Array[Vector2]:
	var out: Array[Vector2] = row(of_body(roster, false), -ROW_Y_M)
	out.append_array(row(of_body(roster, true), ROW_Y_M))
	return out


## Posts for `ids` along y = `y`, centred on x = 0 (the big kinds get more room).
static func row(ids: Array[StringName], y: float) -> Array[Vector2]:
	var widths: Array[float] = []
	var total: float = 0.0
	for id: StringName in ids:
		widths.append(SPACING_M + 2.0 * WIDE.get(id, 0.0))
		total += widths[-1]
	var out: Array[Vector2] = []
	var x: float = -total * 0.5
	for w: float in widths:
		out.append(Vector2(x + w * 0.5, y))
		x += w
	return out


func setup(stage: ArenaStage, _ctx: WorldContext) -> void:
	arena = stage.arena
	var ids: Array[StringName] = kinds(arena.squad_ai.pit.roster)
	var at: Array[Vector2] = spots(arena.squad_ai.pit.roster)
	for i: int in ids.size():
		var post: RangePost = RangePost.new(ids[i], at[i])
		posts.append(post)
		_stand(post)
	@warning_ignore("return_value_discarded")
	arena.wounded.connect(_note)
	@warning_ignore("return_value_discarded")
	arena.kill_landed.connect(
		func(h: Fighter, w: StringName, _d: Vector2, _at: Vector2, _k: StringName) -> void:
			_note(h, w)
	)


func step(_stage: ArenaStage, tick: int) -> void:
	var read: Callable = RangeRead.rate.bind(arena.squad_ai)
	for post: RangePost in posts:
		var died: bool = post.settle(tick, read)
		if died:
			_corpses[post.fighter] = tick
		if read_log != null:
			read_log.observe(post, tick, died, arena.rivet.pos, _k_of(post))
		if post.due(tick, RESPAWN_TICKS):
			_stand(post)
		elif (
			post.fighter.alive()
			and (post.struck_tick < 0 or tick - post.struck_tick > SETTLE_TICKS)
		):
			_face(post)
	_clear_corpses(tick)


func _stand(post: RangePost) -> void:
	if post.fighter != null:
		Log.info("range", "%s stands again at tick %d" % [post.kind, arena.tick])
	var h: Fighter = arena.squad_ai.spawn_member(arena, post.at, post.kind)
	h.pos = post.at
	if arena.squad_ai.mounts.anchors.has(h):
		arena.squad_ai.mounts.anchors[h] = post.at
	post.stand(h)
	h.facing = _want(post)


func _note(h: Fighter, weapon: StringName) -> void:
	for post: RangePost in posts:
		if post.fighter == h:
			post.note(weapon, arena.hit_dir)
			return


## The facing the post wants: toward Rivet, or away from him when `rear`.
func _want(post: RangePost) -> Vector2:
	var to: Vector2 = post.fighter.pos.direction_to(arena.rivet.pos)
	if to.is_zero_approx():
		to = Vector2.DOWN
	return -to if post.rear else to


func _face(post: RangePost) -> void:
	var h: Fighter = post.fighter
	var turn: float = clampf(h.facing.angle_to(_want(post)), -TURN_RAD, TURN_RAD)
	h.facing = h.facing.rotated(turn).normalized()


func _clear_corpses(tick: int) -> void:
	for h: Fighter in _corpses.keys():
		if tick - _corpses[h] >= CORPSE_TICKS:
			arena.hostiles.erase(h)
			@warning_ignore("return_value_discarded")
			_corpses.erase(h)


## The living post Rivet aims at (his aim cone to AIM_M, or within CLOSE_M), or null.
func aimed() -> RangePost:
	var rivet: Fighter = arena.rivet
	var best: RangePost = null
	var best_d: float = INF
	for post: RangePost in posts:
		var off: Vector2 = post.fighter.pos - rivet.pos
		var d: float = off.length()
		var in_cone: bool = d <= AIM_M and rivet.facing.dot(off / maxf(d, 0.001)) >= AIM_COS
		if post.fighter.alive() and (in_cone or d <= CLOSE_M) and d < best_d:
			best = post
			best_d = d
	return best


## Turns the aimed dummy around (front <-> rear); false when none is aimed at.
func toggle_aimed() -> bool:
	var post: RangePost = aimed()
	if post != null:
		post.rear = not post.rear
	return post != null


## Turns every dummy to the same side: all rear unless all already are.
func toggle_all() -> void:
	var all_rear: bool = true
	for post: RangePost in posts:
		all_rear = all_rear and post.rear
	for post: RangePost in posts:
		post.rear = not all_rear


## The post that took the latest hit (null before any).
func latest() -> RangePost:
	var best: RangePost = null
	for post: RangePost in posts:
		if post.struck_tick >= 0 and (best == null or post.struck_tick > best.struck_tick):
			best = post
	return best


## UX-11 (03's ask): the hit's factor as the game applies it, along Rivet -> the dummy.
func _k_of(post: RangePost) -> float:
	if post.fighter == null or post.last_weapon == &"":
		return 1.0
	var dir: Vector2 = (post.fighter.pos - arena.rivet.pos).normalized()
	return RangeRead.k(post.fighter, post.last_weapon, dir, arena.squad_ai)
