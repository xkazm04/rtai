extends Node
## n37 king (run by king_film.gd, dev only): opens the arena, keeps the camera on the King (or
## between him and Rivet) and writes one row per sim tick: where he is, what the fight is doing,
## and what his legs draw. tools read it for the grounding number (docs/bosses/king.md). Reads
## the game, never writes the sim.

const GAME: String = "res://dev/arena/arena.tscn"
const OPEN_FRAME: int = 3
const PRIORITY: int = 61
const SCHEMA: String = "gtai.king-film/1"

var _frame: int = 0
var _out: String = OS.get_environment("KING_OUT")
var _cam: String = OS.get_environment("KING_CAM")
var _stills: Array[int] = []
var _rows: Array[Dictionary] = []
var _last_tick: int = -1
var _saving: bool = false
var _written: bool = false


func _ready() -> void:
	process_priority = PRIORITY
	for part: String in OS.get_environment("KING_STILLS").split(",", false):
		if part.contains("-"):
			for t: int in range(
				part.get_slice("-", 0).to_int(), part.get_slice("-", 1).to_int() + 1
			):
				_stills.append(t)
		else:
			_stills.append(part.to_int())
	if _out != "":
		@warning_ignore("return_value_discarded")
		DirAccess.make_dir_recursive_absolute(_out)


func _process(_delta: float) -> void:
	_frame += 1
	if _frame == OPEN_FRAME:
		var err: Error = get_tree().change_scene_to_file(GAME)
		Log.info("dev", "king_film: open %s -> %d" % [GAME, err])
	var game: ArenaGame = get_tree().current_scene as ArenaGame
	if game == null or game.session == null:
		return
	var hook: BossHook = _hook(game)
	if hook == null or hook.fight == null:
		return
	var f: BossFight = hook.fight
	var rivet: Fighter = game.session.stage.arena.rivet
	if _cam == "king":
		game.view.focus = f.body.pos
	elif _cam == "mid":
		game.view.focus = f.body.pos.lerp(rivet.pos, 0.4)
	var tick: int = game.session.tick()
	if tick == _last_tick or _out == "":
		return
	_last_tick = tick
	_rows.append(_row(tick, f, rivet, game))
	if _stills.has(tick) and not _saving:
		_saving = true
		_grab.call_deferred(tick)


func _hook(game: ArenaGame) -> BossHook:
	for h: ArenaHook in game.session.stage.hooks:
		if h is BossHook:
			return h
	return null


func _row(tick: int, f: BossFight, rivet: Fighter, game: ArenaGame) -> Dictionary:
	var rig: CutRig = _king_rig(game, f.body.id)
	var a: BossAttack = f.attack
	var row: Dictionary = {
		"tick": tick,
		"frame": Engine.get_process_frames(),
		"phase": f.phase,
		"state": int(f.state),
		"attack": String(a.id) if a != null else "",
		"t": f.t,
		"pos": [f.body.pos.x, f.body.pos.y],
		"facing": f.body.facing.angle(),
		"hp": f.body.hp,
		"rivet": [rivet.pos.x, rivet.pos.y],
		"rivet_hp": rivet.hp,
		"dash": f.brain != null and f.brain.mover.lunging(),
		"locked": f.locked,
		"leap": a != null and a.leap_m > 0.0,
		"charge": a != null and a.shape == BossAttack.Shape.CHARGE,
	}
	var km: KingMoves = f.moves as KingMoves
	row["why"] = String(f.brain.why) if f.brain != null else ""
	row["string"] = km.wits.rhythm.string if km != null else 0
	row["breath"] = km.wits.rhythm.left if km != null else 0
	row["stepping"] = km != null and km.steps.left > 0
	row.merge(_drawn(rig))
	return row


## What his rig draws this tick: the legs row, the card's facing and lean, KingMotion's pose.
func _drawn(rig: CutRig) -> Dictionary:
	var out: Dictionary = {
		"legs_row": -1, "card_col": -1, "lean": 0.0, "mode": -1, "hop_m": 0.0, "squash": 1.0
	}
	if rig == null or rig.head_card == null:
		return out
	out["card_col"] = rig.head_card.frame
	out["lean"] = rig.head_card.global_rotation
	var legs: Sprite2D = rig.head_card.get_parent().get_node_or_null(^"legs_card") as Sprite2D
	if legs != null and legs.visible:
		out["legs_row"] = legs.frame / KingLegsCard.COLS
	var motion: Object = rig.get_meta(&"king_motion") if rig.has_meta(&"king_motion") else null
	if motion != null:
		out["mode"] = motion.get("mode")
		out["hop_m"] = motion.get("hop_m")
		out["squash"] = motion.get("squash")
	return out


func _king_rig(game: ArenaGame, id: int) -> CutRig:
	for n: Node in game.find_children("*", "CutRig", true, false):
		var rig: CutRig = n as CutRig
		if rig != null and rig.actor_id == id and rig.get_parent() is KingRigs:
			return rig
	return null


func _grab(tick: int) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var err: Error = image.save_png(_out.path_join("t%d.png" % tick))
	if err != OK:
		Log.warn("dev", "king_film: still t%d failed (%s)" % [tick, error_string(err)])
	_saving = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		_write()


func _write() -> void:
	if _written or _out == "":
		return
	_written = true
	var file: FileAccess = FileAccess.open(_out.path_join("probe.json"), FileAccess.WRITE)
	if file == null:
		Log.error("dev", "king_film: cannot write probe.json in %s" % _out)
		return
	@warning_ignore("return_value_discarded")
	file.store_string(JSON.stringify({"schema": SCHEMA, "rows": _rows}))
	file.close()
