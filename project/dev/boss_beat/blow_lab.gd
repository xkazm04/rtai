extends Node
## n45 boss-beat, headless: the boss bot against one boss, many seeds in one process, every blow of
## the boss and his helpers logged (BlowWatch). The arena's own args pick the boss and the bot
## (--boss, --phase, --bot-human, --bot-style); GTAI_BLOW_LAB is a JSON object: seeds, s (seconds a
## fight at most), out (a JSON file), alone (end a fight when his helpers are down). Run by
## tools/bosses/beat.mjs.

var _cfg: Dictionary = {}


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var given: Variant = JSON.parse_string(OS.get_environment("GTAI_BLOW_LAB"))
	if given is Dictionary:
		_cfg = given
	var fights: Array[Dictionary] = []
	var seeds: Variant = _cfg.get("seeds", [])
	for salt: Variant in seeds if seeds is Array else []:
		RunMemory.restore({})
		fights.append(_fight(int(str(salt))))
	var file: FileAccess = FileAccess.open(str(_cfg.get("out", "")), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(fights))
	get_tree().quit(0 if ok else 1)


func _fight(salt: int) -> Dictionary:
	var s: ArenaSession = ArenaSession.open(Events, Data, salt)
	var watch: BlowWatch = BlowWatch.new()
	var room: RoomWatch = RoomWatch.new()
	var seen: SeenWatch = SeenWatch.new()
	var cars: KingCarWatch = KingCarWatch.new()
	var apart: ApartWatch = ApartWatch.new()
	for h: ArenaHook in s.stage.hooks:
		if h is BossHook:
			watch.boss = h
			room.boss = h
			seen.boss = h
			cars.boss = h
			apart.boss = h
	s.stage.hooks.append_array([watch, room, seen, cars, apart] as Array[ArenaHook])
	s.world.loop().set_input(BossBot.new(s.stage, s.actions))
	for tick: int in int(str(_cfg.get("s", 120))) * 60:
		s.step()
		if watch.boss.defeated_tick >= 0 or (_cfg.get("alone", false) and _alone(watch.boss)):
			break
	var told: Dictionary = watch.boss.telemetry()
	var out: Dictionary = {
		"seed": salt,
		"ticks": watch.ticks,
		"together": watch.together,
		"states": watch.states,
		"held": watch.boss.adds.beat.held if watch.boss.adds.beat != null else 0,
		"won": watch.boss.defeated_tick >= 0,
		"deaths": s.stage.deaths,
		"taken": told["dealt"],
		"stance": told["stance"],
		"adds": [told["adds_spawned"], told["adds_tries"], told["adds_landed"]],
		"hash": s.world.loop().state_hash(),
		"blows": watch.rows,
	}
	out.merge({"room": room.out, "why": room.why, "seen": seen.rows, "cars": cars.to_dict()})
	out.merge({"apart": apart.out, "in_one": apart.runs})
	s.close()
	return out


## His helpers came and are all down.
static func _alone(boss: BossHook) -> bool:
	return not boss.adds.fights.is_empty() and boss.adds.standing() == 0
