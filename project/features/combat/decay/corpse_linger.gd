class_name CorpseLinger
extends Node2D
## n45 dead-linger, the hand on the drawings (render only): tells the LingerLedger where each dead
## body lies and what the camera shows, and frees a body's drawing once the ledger lets it go. A man
## who lies on a rig loses it when the sim drops him; his lying sprites are taken over here before
## the rigs move on, as CrowdRemains does for the city's crowd. The kills' own copies and the robots
## stay with KillView and ArenaRobotRigs, which ask the same ledger.

## After the World's tick, before ArenaRigs fills the feed (RigTickOrder).
const PRIORITY: int = RigTickOrder.WORLD_FIRST
## Under the living, as StreetDeadRest.
const UNDER_ACTORS: int = -1

var decay: LingerDecay = null
var kills: KillView = null
## Fixtures whose body decayed (CorpseDecayHook.gone; CorpseFade hands it over): undrawn.
var gone: Dictionary[int, bool] = {}
var _host: ArenaRobotRigs = null
## The dead men the rigs drew last frame.
var _lay: Dictionary[int, bool] = {}
var _kept: Dictionary[int, Node2D] = {}


## Under `host`'s rigs when its clock is a lingering one; null = the switch is off.
static func attach(host: ArenaRobotRigs) -> CorpseLinger:
	var clock: RobotDeathDecay = host.deaths.clock
	if clock == null or not clock.decay is LingerDecay:
		return null
	var out: CorpseLinger = CorpseLinger.new()
	out.decay = clock.decay as LingerDecay
	out._host = host
	out.process_priority = PRIORITY
	out.z_index = UNDER_ACTORS
	host.rigs.add_child(out)
	return out


func _process(_delta: float) -> void:
	var arena: CombatArena = _host.arena
	if arena == null:
		return
	if kills == null:
		kills = _host.deaths.clock.kills
	var book: LingerLedger = decay.ledger()
	book.picture = VehicleCull.screen_m(_host.rigs, 0.0)
	book.near = arena.rivet.pos
	var lies: Dictionary[int, bool] = {}
	var up: Dictionary[int, bool] = {}
	for h: Fighter in arena.hostiles:
		if h.alive():
			up[h.id] = true
			if book.has(h.id):
				_stood_up(h.id)
		elif not h.brain_owned:
			book.add(h.id, arena.tick)
			book.place(h.id, h.pos)
			if not _elsewhere(h):
				lies[h.id] = true
	for id: int in _lay:
		if not lies.has(id) and not up.has(id) and not _host.consumed.has(id):
			_take(id)
	_lay = lies
	_let_go()


## Drawn by a kill's copy or a robot's card, or not drawn at all.
func _elsewhere(h: Fighter) -> bool:
	return _host.consumed.has(h.id) or gone.has(h.id) or ArenaRobotRigs.takes(h)


## The lying sprites of a man the sim let go, off his rig or off StreetDeadRest.
func _take(id: int) -> void:
	var rigs: CharacterRigs = _host.rigs
	var parts: Array[Node2D] = rigs.rest.take(id, rigs.rig_for(id))
	if parts.is_empty():
		return
	var body: Node2D = Node2D.new()
	add_child(body)
	for part: Node2D in parts:
		part.reparent(body)
	_kept[id] = body


func _let_go() -> void:
	for id: int in decay.bodies.released:
		if kills != null:
			kills.release_body(id)
	for id: int in _kept.keys():
		if decay.stays(id):
			_kept[id].modulate = decay.tint_of(id)
		else:
			_drop(id)


## A dummy is on his feet again: nothing of his death stays.
func _stood_up(id: int) -> void:
	decay.bodies.forget(id)
	if kills != null:
		kills.release_body(id)
	if _kept.has(id):
		_drop(id)


func _drop(id: int) -> void:
	_kept[id].queue_free()
	@warning_ignore("return_value_discarded")
	_kept.erase(id)


## The body kept here for `id`, or null (dev counters).
func kept(id: int) -> Node2D:
	return _kept.get(id)
