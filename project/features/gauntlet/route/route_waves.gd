class_name RouteWaves
extends GauntletWaves
## n43 run (--run-n43): the gauntlet with a road map. After a cleared wave and its cards the
## player picks the next block from the two or three his lane reaches (RouteMap); the block is
## laid, its crowd composed (RouteRoster), and its goal (RouteGoal) runs the wave. What the block
## paid steers the hand dealt at its clear. The picker is the pilot, or the choice screen when
## picks are manual.

signal route_offered(blocks: Array[RouteBlock])

var map: RouteMap
## The blocks open to choose from now (empty = no question).
var ways: Array[RouteBlock] = []
## The block being fought, or the one just chosen.
var here: RouteBlock = null
var goal: RouteGoal = null
var _orders: RouteOrders = RouteOrders.new()
var _gift: int = 0
var _stage: ArenaStage
## --road-ahead-n45: how far the picture reaches (null = off).
var _sight: SquadWalkIn = null


## The gauntlet's waves: with the map, or as they were.
static func shipped() -> GauntletWaves:
	return RouteWaves.new() if RouteTable.on() else GauntletWaves.new()


func setup(stage: ArenaStage, ctx: WorldContext) -> void:
	super.setup(stage, ctx)
	_stage = stage
	map = RouteMap.new(
		ctx.rng, RouteStreet.places(_street), _composer.boss_every, RouteTable.shared()
	)
	here = map.column(1)[0]
	(stage.arena.squad_ai as GauntletStreet.StreetSquad).orders = _orders
	if LaunchArgs.on(RouteTail.FLAG):
		_sight = walk_in if walk_in != null else SquadWalkIn.new()
		_orders.patient = true
	if _run.purse == null and LaunchArgs.value(RunPurse.FLAG) != "off":
		_run.purse = RoutePurse.for_road(Overclock.of(stage.arena))


func bind_choices(tape: ChoiceTape) -> void:
	super.bind_choices(tape)
	choices.register(&"route", _take_route)


func choosing() -> bool:
	return super.choosing() or not ways.is_empty()


func step(stage: ArenaStage, tick: int) -> void:
	if choosing() or done:
		return
	for wave: GauntletLiveWave in _live:
		var live: RouteLiveWave = wave as RouteLiveWave
		if live.goal.step(live, tick):
			RouteStreet.open_seam(_street, stage.arena)
			live.break_off(stage, tick)
			_next_wave_tick = -1  # it is won: nobody walks in on the rout
			Log.info("gauntlet", "goal %s met, tick %d" % [live.goal.rule().id, tick])
	if _sight != null:
		_orders.out_m = _sight.reach().x
	var gone: Array[Fighter] = _orders.gone(stage.arena)
	if not gone.is_empty():
		for wave: GauntletLiveWave in _live:
			(wave as RouteLiveWave).sweep(gone)
	super.step(stage, tick)


## The seam stays shut until the road is chosen: the block behind it is not laid yet.
func _between(stage: ArenaStage, tick: int) -> void:
	var combat: GauntletCombat = stage.arena as GauntletCombat
	if not combat.wave_live:
		super._between(stage, tick)
		return
	combat.wave_live = false
	_orders.clear()
	_pay()
	_clear_block()
	if done:
		_street.forward_limit = INF


func _pay() -> void:
	var paid: RouteTable.Reward = here.reward if goal != null and goal.won() else null
	draw.asked = paid
	_gift = paid.cards if paid != null else 0
	if paid != null and paid.scrap > 0 and _run.purse != null:
		_run.purse.add(paid.scrap, &"route")
	if not _run.route.is_empty():
		_run.route[-1]["won"] = paid != null


func _next_offer() -> void:
	if _gift > 0:
		spend.extra = true
		_gift = 0
	super._next_offer()
	if pending.is_empty() and not done:
		draw.asked = null
		spend.extra = false
		_ask()


func _ask() -> void:
	var open: Array[RouteBlock] = map.reach(_run.wave + 1, _lane())
	if open.size() == 1:
		_go(open[0], open)
		return
	ways = open
	if choices.playing:
		choices.settle(&"route", func() -> bool: return not ways.is_empty())
	elif manual_picks:
		route_offered.emit(ways)
	elif not choose_route(_picker.route(ways)):
		Log.error("gauntlet", "bot could not take its route")


## The lane Rivet comes from (-1: a single block, every lane is open).
func _lane() -> int:
	return here.lane if map.column(here.wave).size() > 1 else -1


## Takes the way at `index`: a recorded decision, like a card (ChoiceTape).
func choose_route(index: int) -> bool:
	return choices.take(&"route", index)


func _take_route(index: int) -> bool:
	if index < 0 or index >= ways.size():
		return false
	var open: Array[RouteBlock] = ways
	ways = []
	_go(open[index], open)
	return true


func _go(block: RouteBlock, open: Array[RouteBlock]) -> void:
	here = block
	var row: Dictionary = block.to_dict()
	var lanes: Array[int] = []
	for way: RouteBlock in open:
		lanes.append(way.lane)
	row["open_lanes"] = lanes
	_run.route.append(row)
	RouteStreet.lay_next(_street, _stage, block.place, _sight)
	_street.forward_limit = INF


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	out.put_32(ways.size())
	out.put_32(here.wave)
	out.put_32(here.lane)
	for wave: GauntletLiveWave in _live:
		var live: RouteGoal = (wave as RouteLiveWave).goal
		out.put_8(live.state)
		out.put_32(live.groups)
		out.put_32(live.ran_off)
	out.put_32(_orders.runners.size())


## The rows of the blocks taken so far (the map draws the road walked).
func walked() -> Array[Dictionary]:
	return _run.route


## The youngest wave in play (null between waves).
func newest() -> RouteLiveWave:
	return _newest_started() as RouteLiveWave


## Who stands on `block`: the very roster it will field.
func roster_of(block: RouteBlock) -> Array[StringName]:
	return RouteRoster.compose(_composer, block)


func plan_of(block: RouteBlock) -> GauntletSegment:
	return RouteStreet.plan(_street, block.place)


func _schedule(stage: ArenaStage, tick: int) -> void:
	if here.wave != _run.wave + 1:  # the last wave ran out of time: the next one walks in on it
		here = map.forced(_run.wave + 1, _lane())
		_run.route.append(here.to_dict().merged({"forced": true}))
	goal = RouteGoal.new(here)
	var roster: Array[StringName] = RouteRoster.compose(_composer, here)
	(stage.arena as GauntletCombat).note_roster(encounter, roster)
	_live.append(_make_wave(roster, _slots(stage.arena)))
	_fill(stage, tick)


func _make_wave(roster: Array[StringName], slots: int) -> GauntletLiveWave:
	var wave: RouteLiveWave = RouteLiveWave.new(roster, slots, goal)
	wave.bosses = bosses
	wave.rng = _rng
	return wave
