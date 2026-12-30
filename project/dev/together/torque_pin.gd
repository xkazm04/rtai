extends Node
## n45 torque-pin: does Torque hold Rivet where no way leads out, or did the bot not try?
##   node tools/dev/run.mjs torque_pin --part=street --first=206 --seeds=5 --gauntlet-boss=on
##   node tools/dev/run.mjs torque_pin --part=arena --first=1 --seeds=5 --boss=torque
## with --n45=on --torque-pin-n45=off (or on).
## Every EVERY ticks PinRoom looks for a way on foot, by dodge or by vault. One line a fight, one
## for each time without a way (`none`) and each longer time without one on foot.
##   ... --tapes=<dir> : each street fight as a tape for tools/film/take.mjs dev/fuzz/tape_gauntlet.
##   ... --part=street --first=206 --try=2100 : that fight again up to tick 2100 for each PinEscape
## plan; prints how far each got from there in TRY_TICKS, and when he had a way on foot again.

const KNOWN_FLAGS: PackedStringArray = [
	"--part", "--first", "--seeds", "--ticks", "--try", "--plans", "--trace", "--tapes"
]
const EVERY: int = 5
const LONG: int = 30
const TRY_TICKS: int = 60

var _args: ArenaArgs
var _room: PinRoom = PinRoom.new()
var _ticks: Array[int]
var _way: PinRoom.Way
var _since: int
var _note: String
var _none: Array[int]


func _ready() -> void:
	_args = ArenaArgs.parse()
	_go.call_deferred()


func _go() -> void:
	var first: int = _args.text("--first", "206").to_int()
	var cut: int = _args.text("--try", "0").to_int()
	if cut > 0:
		_try(first, cut)
	else:
		for s: int in range(first, first + _args.text("--seeds", "5").to_int()):
			_count(s)
	get_tree().quit()


func _open(seed_value: int, plan: PinEscape = null) -> PinFight:
	if _args.text("--part", "street") == "street":
		return PinFight.on_street(seed_value, plan)
	return PinFight.in_arena(seed_value, plan)


func _count(seed_value: int) -> void:
	var fight: PinFight = _open(seed_value)
	var limit: int = _args.text("--ticks", "5400").to_int()
	_ticks = [0, 0, 0, 0]
	_none = []
	_way = PinRoom.Way.FOOT
	_since = 0
	var up: int = 0
	var steps: PinSteps = PinSteps.new()
	var tapes: String = _args.text("--tapes")
	if tapes != "":
		fight.session.world.loop().start_recording()
	while fight.session.tick() < limit and not fight.over():
		fight.step()
		var boss: BossHook = fight.boss
		up += 1 if boss != null and boss.defeated_tick < 0 else 0
		steps.watch(fight)
		_trace(fight)
		if fight.session.tick() % EVERY == 0 and fight.session.stage.arena.rivet.alive():
			_look(seed_value, fight)
	_turn(seed_value, fight.session.tick(), PinRoom.Way.FOOT)
	_say(seed_value, fight, up)
	Log.info("pin", "seed %d: %s" % [seed_value, steps.said()])
	if tapes != "":
		var path: String = tapes.path_join("seed_%d.json" % seed_value)
		Log.info("pin", "%s: %d" % [path, fight.session.world.loop().finish_recording().save(path)])
	fight.close()


func _say(seed_value: int, fight: PinFight, up: int) -> void:
	var blows: int = 0
	if fight.boss != null:
		for id: StringName in fight.boss.tries:
			blows += fight.boss.tries[id]
	(
		Log
		. info(
			"pin",
			(
				"seed %d: %d ticks, Torque up %d, %d blows (%.1f a minute); foot/dodge/vault/none %s, none %s"
				% [
					seed_value,
					fight.session.tick(),
					up,
					blows,
					blows * 3600.0 / maxi(up, 1),
					_ticks,
					_none,
				]
			)
		)
	)


func _look(seed_value: int, fight: PinFight) -> void:
	var way: PinRoom.Way = _room.look(fight.session.stage)
	_ticks[way] += EVERY
	var tick: int = fight.session.tick()
	if way != _way:
		_turn(seed_value, tick, way)
	if way != PinRoom.Way.NONE:
		return
	var at: Vector2 = fight.session.stage.arena.rivet.pos
	_note = "at %s, cage %.1f m2, %s" % [at.snappedf(0.1), _room.cage_m2(), _by(fight, at)]


## The spell that ends now is written down.
func _turn(seed_value: int, tick: int, way: PinRoom.Way) -> void:
	var length: int = tick - _since
	if _way == PinRoom.Way.NONE:
		_none.append(length)
		Log.info("pin", "seed %d: none %d-%d (%d) %s" % [seed_value, _since, tick, length, _note])
	elif _way != PinRoom.Way.FOOT and length >= LONG:
		Log.info(
			"pin",
			"seed %d: only %s %d-%d (%d)" % [seed_value, PinRoom.NAMES[_way], _since, tick, length]
		)
	_way = way
	_since = tick


func _by(fight: PinFight, at: Vector2) -> String:
	if fight.boss == null or not _room.by_boss and _args.text("--trace") == "":
		return "by walls"
	var f: BossFight = fight.boss.fight
	return (
		"by Torque at %s (%.2f m) %s %s"
		% [
			f.body.pos.snappedf(0.1),
			at.distance_to(f.body.pos),
			BossFight.State.keys()[f.state],
			f.attack.id if f.attack != null else &"-",
		]
	)


func _try(seed_value: int, cut: int) -> void:
	var out: int = 0
	var part: PackedStringArray = _args.text("--plans", "0-%d" % (PinEscape.TURNS * 2 - 1)).split(
		"-"
	)
	for i: int in range(part[0].to_int(), part[1].to_int() + 1):
		var plan: PinEscape = PinEscape.make(cut, i)
		var fight: PinFight = _open(seed_value, plan)
		while fight.session.tick() < cut:
			fight.step()
		var from: Vector2 = fight.session.stage.arena.rivet.pos
		var foe: Vector2 = fight.boss.fight.body.pos if fight.boss != null else Vector2.INF
		Log.info("pin", "from %s, Torque %s" % [from, foe])
		if i == part[0].to_int():
			_scene(fight)
		var free: int = -1
		var far: float = 0.0
		while fight.session.tick() < cut + TRY_TICKS and free < 0:
			fight.step()
			far = maxf(far, fight.session.stage.arena.rivet.pos.distance_to(from))
			if fight.session.tick() % EVERY == 0:
				var way: PinRoom.Way = _room.look(fight.session.stage)
				free = fight.session.tick() - cut if way == PinRoom.Way.FOOT else -1
		out += 1 if free >= 0 else 0
		Log.info(
			"pin",
			"%s: %.1f m, %s" % [plan.said(), far, "free after %d" % free if free >= 0 else "held"]
		)
		fight.close()
	Log.info("pin", "seed %d tick %d: %d plans got out" % [seed_value, cut, out])


## What stands round him at the cut.
func _scene(fight: PinFight) -> void:
	var stage: ArenaStage = fight.session.stage
	var me: Fighter = stage.arena.rivet
	Log.info("pin", "Rivet %s r %.2f hp %.0f" % [me.pos, me.radius_m, me.hp])
	for box: Rect2 in stage.walls.boxes:
		if box.grow(1.2).has_point(me.pos):
			Log.info("pin", "box %s to %s" % [box.position, box.end])
	for i: int in stage.walls.moving.size():
		var frame: Transform2D = stage.walls.moving.frames[i]
		if frame.origin.distance_to(me.pos) < 4.0:
			var half: Vector2 = stage.walls.moving.halves[i]
			Log.info("pin", "car %s %.2f rad half %s" % [frame.origin, frame.get_rotation(), half])
	for h: Fighter in stage.arena.hostiles:
		if h.alive() and h.pos.distance_to(me.pos) < 4.0:
			Log.info("pin", "%s %s %.2f m" % [h.archetype, h.pos, h.pos.distance_to(me.pos)])
	Log.info("pin", "way %s, cage %.2f m2" % [PinRoom.NAMES[_room.look(stage)], _room.cage_m2()])


## --trace=<from>-<to>: where both stand, every tenth tick.
func _trace(fight: PinFight) -> void:
	var span: PackedStringArray = _args.text("--trace", "0-0").split("-")
	var tick: int = fight.session.tick()
	if fight.boss == null or tick % 10 != 0 or tick < span[0].to_int() or tick > span[1].to_int():
		return
	var at: Vector2 = fight.session.stage.arena.rivet.pos
	var pin: TorquePin = (fight.boss.fight.moves as TorqueMoves).pin
	(
		Log
		. info(
			"pin",
			(
				"%d Rivet %s %s goal %s"
				% [
					tick,
					at.snappedf(0.01),
					_by(fight, at),
					pin.goal,
				]
			)
		)
	)
