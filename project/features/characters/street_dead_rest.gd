class_name StreetDeadRest
extends Node2D
## n10 world: a near corpse's rig goes back to the pool after its hold (RigSelect.CORPSE_HOLD_TICKS)
## and the baked crowd used to take the body over: at its sim point, not where the plan pose lay (a
## pelvis and a push away), in another pose, with no shadow or near side, a visible pop 1.5 s after
## every death. This keeps the plan pose's sprites where they lay until the corpse leaves the feed
## (the sim's despawn, or past the feed radius); the city skips its atlas cell (ids()). View only.
## ENABLED false = the swap (before).

const ENABLED: bool = true
## The kept bodies at most: past it the one furthest from the new body goes (to the atlas in the
## city; the fight's dead have none, so the oldest vanished though it lay in the picture).
const CAP: int = 48
## Under the actors band's rigs and baked crowd (relative z): the living walk over the dead.
const UNDER_ACTORS: int = -1
## The sprites a lying body is made of, under its card, bottom first.
const PARTS: Array[String] = [
	StreetDeadHeading.SHADOW_NODE, StreetDeadHeading.SIDE_NODE, StreetDeadPlan.NODE
]

var _kept: Dictionary[int, Array] = {}
## n45 crowd-upright: the actor's rig, and every slot now dead in the sim (follow()).
var _rig_of: Callable = Callable()
var _dead_now: Callable = Callable()


func _init() -> void:
	z_index = UNDER_ACTORS


## n45 (--crowd-upright-n45): one body, one drawing. A body kept here stays while the sim has it
## dead, however far Rivet goes; one the crowd layer drew keeps that drawing when he comes near.
func follow(rig_of: Callable, dead_now: Callable) -> void:
	_rig_of = rig_of
	_dead_now = dead_now


## Keeps `rig`'s plan pose as it comes off its rig, settled at the end of its fall. Nothing for a
## body not lying yet (no plan pose: the atlas draws its fall) or no longer a dead row of `feed`.
func adopt(rig: CutRig, feed: RigFeed) -> void:
	var card: Sprite2D = rig.head_card
	if not ENABLED or card == null or card.get_node_or_null(StreetDeadPlan.NODE) == null:
		return
	var i: int = feed.ids.find(rig.actor_id)
	if i < 0 or i >= feed.count or not feed.has_flag(i, RigFeed.Flag.DEAD):
		return
	RigCarry.keep(rig)  # RigInput just put the rig on its sim point: the body lies past it
	StreetDeadPlan.draw(rig, card, StreetWalkerCards.row_of(rig), card.global_scale.x, 1.0)
	keep(rig.actor_id, card)


## Moves the lying sprites off `card` to this layer, where they lie, and restores the card.
func keep(actor: int, card: Sprite2D) -> void:
	if _kept.size() >= CAP:
		drop(_furthest(card.global_position))
	var parts: Array = []
	for part: String in PARTS:
		var sprite: Node2D = card.get_node_or_null(part) as Node2D
		if sprite != null:
			sprite.reparent(self)
			parts.append(sprite)
	_kept[actor] = parts
	card.self_modulate.a = 1.0
	card.remove_meta(StreetDeadPlan.FREE)


func _furthest(from: Vector2) -> int:
	var out: int = _kept.keys()[0]
	var most: float = -1.0
	for actor: int in _kept:
		var top: Sprite2D = top_sprite(actor)
		var d: float = top.global_position.distance_to(from) if top != null else INF
		if d > most:
			most = d
			out = actor
	return out


## n45: `actor`'s body leaves the sim (CrowdRemains keeps it): its lying sprites, off this layer's
## books. A `rig` still showing them gives them up first. Empty = the atlas drew the body.
func take(actor: int, rig: CutRig) -> Array[Node2D]:
	var card: Sprite2D = rig.head_card if rig != null else null
	if not _kept.has(actor) and card != null and card.get_node_or_null(StreetDeadPlan.NODE) != null:
		keep(actor, card)
	var held: Array = _kept.get(actor, [])
	var parts: Array[Node2D] = []
	parts.assign(held)
	@warning_ignore("return_value_discarded")
	_kept.erase(actor)
	return parts


## `chosen` (feed rows) without the bodies kept here: one kept body never takes a rig again (a new
## rig has no blow to read, so the body would turn on it).
func free_of(chosen: PackedInt32Array, feed: RigFeed) -> PackedInt32Array:
	if _kept.is_empty() and not _rig_of.is_valid():
		return chosen
	var out: PackedInt32Array = PackedInt32Array()
	for i: int in chosen:
		if not _kept.has(feed.ids[i]) and not _drawn_far(feed, i):
			@warning_ignore("return_value_discarded")
			out.append(i)
	return out


## A dead row no rig draws: the crowd layer has him.
func _drawn_far(feed: RigFeed, i: int) -> bool:
	if not _rig_of.is_valid() or not feed.has_flag(i, RigFeed.Flag.DEAD):
		return false
	return _rig_of.call(feed.ids[i]) == null


## Lets go of the bodies whose row left `feed` or got up.
func sync(feed: RigFeed) -> void:
	if _kept.is_empty():
		return
	var dead: Dictionary[int, bool] = {}
	for i: int in feed.count:
		if feed.has_flag(i, RigFeed.Flag.DEAD):
			dead[feed.ids[i]] = true
	if _dead_now.is_valid() and not dead.has_all(_kept.keys()):
		dead = _dead_now.call()
	for actor: int in _kept.keys():
		if not dead.has(actor):
			drop(actor)


## Removes a kept body's sprites.
func drop(actor: int) -> void:
	for part: Node2D in _kept.get(actor, []):
		remove_child(part)
		part.queue_free()
	@warning_ignore("return_value_discarded")
	_kept.erase(actor)


## The top sprite of `actor`'s kept body (its pose, drawn last); null = not kept.
func top_sprite(actor: int) -> Sprite2D:
	var parts: Array = _kept.get(actor, [])
	if parts.is_empty():
		return null
	var top: Node2D = parts[parts.size() - 1]
	return top as Sprite2D


## The kept bodies' actor ids (the city's rig slots: their atlas cells stay undrawn).
func ids() -> PackedInt32Array:
	return PackedInt32Array(_kept.keys())
