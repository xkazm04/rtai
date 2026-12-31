extends Node
## n45 war-stomp (dev, needs a window): twelve stomps of a war machine out of its own brain, with
## Rivet put beside it from twelve sides. One row a stomp: how many ticks before the blow the
## body, as it is drawn, first moved and the foot was first up.
##   GTAI_STOMP_OUT=<abs .json> [GTAI_STOMP_STILLS=<abs folder>]
##   [GTAI_STOMPS=12] [GTAI_STOMP_PPM=32] [GTAI_STOMP_SHELLS=1: its cannon, WarShellCount]
##   node tools/dev/run.mjs project/dev/war_stomp/war_stomp.tscn --windowed --fixed-fps=60
##     --seed=1 [--war-stomp-n45=on]
## It is survival's yard; the scene puts the machine there and holds the wave's men out of sight.
## By environment, because the fight refuses flags it does not know.

const KNOWN_FLAGS: PackedStringArray = ["--seed"]
const FIGHT: String = "res://dev/survival/survival.tscn"
const KIND: StringName = &"war_machine"
const BESIDE_M: float = 2.3
const AWAY_M: float = 16.0
## Ticks to the blow at which a still is kept, and ticks after it.
const TELL_AT: PackedInt32Array = [44, 36, 24, 12, 3]
const AFTER_AT: PackedInt32Array = [0, 3, 8, 30, 60]
const CUT: Vector2i = Vector2i(480, 400)
const MOST_TICKS: int = 3000
## Less than this is no sign: the lean (radians) and the share of its height.
const LEAN: float = 0.03
const TALL: float = 0.03

var _eyes: DoctorEyes = DoctorEyes.new()
var _foe: Fighter = null
var _rows: Array[Dictionary] = []
var _row: Dictionary = {}
var _wide: int = 12
var _last: int = -1
var _keep: String = ""
var _rest: float = 0.0
var _shells: WarShellCount = null


func _ready() -> void:
	if OS.has_environment("GTAI_STOMPS"):
		_wide = OS.get_environment("GTAI_STOMPS").to_int()
	if OS.has_environment("GTAI_STOMP_SHELLS"):
		_shells = WarShellCount.new()
		_rows = _shells.rows
	process_priority = 1000
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)
	var fight: Node = (load(FIGHT) as PackedScene).instantiate()
	if OS.has_environment("GTAI_STOMP_PPM"):
		fight.set("camera_ppm", OS.get_environment("GTAI_STOMP_PPM").to_float())
	add_child(fight)


func _process(_delta: float) -> void:
	_keep = ""
	if not _eyes.open(self) or _eyes.stage == null or _eyes.cast == null:
		return
	var tick: int = _eyes.tick()
	if tick == _last:
		return
	_last = tick
	var arena: CombatArena = _eyes.stage.arena
	arena.rivet.hp = arena.rivet.max_hp
	if _foe == null:
		if tick > 30:
			var beside: float = BESIDE_M if _shells == null else WarShellCount.BAND_M
			var at: Vector2 = arena.rivet.pos + Vector2.LEFT * beside
			_foe = arena.squad_ai.spawn_member(arena, at, KIND)
			Log.info("war_stomp", "a machine at %s, tick %d" % [at, tick])
		return
	for h: Fighter in arena.hostiles:  # alive, or the wave is won and the game waits for a card
		if h != _foe and arena.squad_ai.minds.has(h.id):
			h.pos = _foe.pos + Vector2(0.0, AWAY_M)
			arena.squad_ai.minds[h.id].stun_until = tick + 30
	if _shells == null:
		_watch(arena, arena.squad_ai.minds[_foe.id], tick)
	elif _card() != null:
		_keep = _shells.watch(arena, _foe, arena.squad_ai.minds[_foe.id], _card())
	if _rows.size() >= _wide or tick > MOST_TICKS:
		_finish()


func _watch(arena: CombatArena, mind: SquadMind, tick: int) -> void:
	var e: EnemyAgent = mind.agent
	var told: bool = e.state == EnemyAgent.State.WINDUP and mind.walker.attack.melee
	var card: Sprite2D = _card()
	if card == null:
		return
	if told:
		if _row.is_empty():
			_row = {
				"tick": tick, "side": _rows.size() * 30, "span": e.timer + 1, "body": 0, "foot": 0
			}
			_rest = card.scale.y
		var bent: bool = absf(card.rotation) > LEAN or absf(card.scale.y / _rest - 1.0) > TALL
		var up: bool = card.frame_coords.y == WarStomp.UP_ROW
		if _row["body"] == 0 and (bent or up):
			_row["body"] = e.timer
		if _row["foot"] == 0 and up:
			_row["foot"] = e.timer
		if e.timer in TELL_AT:
			_keep = "tell_%02d_%02d" % [_rows.size(), e.timer]
		return
	var age: int = tick - e.shot_tick
	if not _row.is_empty():
		_row["hurt"] = arena.tick - arena.rivet.hurt_tick <= 1
		_rows.append(_row)
		Log.info("war_stomp", JSON.stringify(_row))
		_row = {}
	if not _rows.is_empty() and age in AFTER_AT:
		_keep = "after_%02d_%02d" % [_rows.size() - 1, age]
	if _rows.is_empty() or age == 45:
		var side: Vector2 = Vector2.from_angle(deg_to_rad(30.0 * _rows.size()))
		arena.rivet.pos = _foe.pos + side * BESIDE_M


func _card() -> Sprite2D:
	var rig: CutRig = _eyes.cast.robots.rig_for(_foe.id)
	return (
		rig.get_meta(FoeWarCardView.CARD)
		if rig != null and rig.has_meta(FoeWarCardView.CARD)
		else null
	)


func _drawn() -> void:
	var folder: String = OS.get_environment("GTAI_STOMP_STILLS")
	if _keep.is_empty() or folder.is_empty():
		return
	var image: Image = get_viewport().get_texture().get_image()
	var at: Vector2i = Vector2i(_eyes.to_pixel(_foe.pos, Vector2(image.get_size())))
	if _shells != null:
		at = image.get_size() / 2
	var size: Vector2i = CUT if _shells == null else image.get_size()
	var cut: Rect2i = Rect2i(at - size / 2, size).intersection(
		Rect2i(Vector2i.ZERO, image.get_size())
	)
	if image.get_region(cut).save_png(folder.path_join(_keep + ".png")) != OK:
		Log.error("war_stomp", "no still in %s" % folder)


func _finish() -> void:
	set_process(false)
	var hash_now: String = _eyes.world.loop().state_hash()
	var f: FileAccess = FileAccess.open(OS.get_environment("GTAI_STOMP_OUT"), FileAccess.WRITE)
	var out: Dictionary = {"on": WarStomp.on(), "hash": hash_now, "tick": _last, "stomps": _rows}
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok and _rows.size() >= _wide else 1)
