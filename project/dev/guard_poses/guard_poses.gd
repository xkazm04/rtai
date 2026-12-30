extends Node2D
## n45 guard-poses (dev): a King's guard from all eight sides at the camera of a boss fight, through
## one wait with the arm up, one blow and one death. No fight runs: the script below says his state
## tick by tick; the upper row is drawn as shipped, the lower one with the poses. GTAI_BOARD_OUT=
## <abs dir> ends the run after one round and saves parts.json there: every sprite as it stands at
## each tick of SHOTS, so a picture can be put together without a window.
## Usage: node tools/dev/run.mjs project/dev/guard_poses/guard_poses.tscn --windowed

const SIDES: int = 8
const APART_M: float = 3.0
const ROW_M: float = 4.0
const PPM: float = 52.0
## Tick -> what a still there shows.
const SHOTS: Dictionary[int, String] = {
	20: "walk", 62: "waits", 102: "locked", 124: "blow", 160: "spent", 196: "falls", 230: "down"
}
const TELL: int = 30
const HELD: int = 36
const DEAD: int = 190
const LAST: int = 240

var _rows: Array[KingRigs] = []
var _parts: Dictionary[String, Array] = {}
var _guards: Array[BossFight] = []
var _tick: int = 0
## Microseconds either row took to pose its guards, over the round.
var _cost: Array[int] = [0, 0]


func _ready() -> void:
	ViewMode.select("tilt")
	var cam: Camera2D = Camera2D.new()
	cam.zoom = ViewMode.shared().zoom_of(PPM / Ink.PX_PER_M)
	cam.position = Ink.px(Vector2(APART_M * (SIDES - 1) * 0.5, ROW_M * 0.5 - 0.7))
	add_child(cam)
	for i: int in 2:
		var row: KingRigs = KingRigs.new()
		row.poses = null if i == 0 else GangPoses.new()
		row.position = Ink.px(Vector2(0.0, ROW_M * i))
		add_child(row)
		_rows.append(row)
	RenderingServer.set_default_clear_color(Color("#6E6464"))
	var spec: BossSpec = BossSpec.shipped(&"king_gang")
	for i: int in SIDES:
		var dice: RandomNumberGenerator = RngRegistry.new(1).stream(spec.rng)
		var f: BossFight = BossFight.new(spec, dice, Vector2(APART_M * i, 0.0))
		f.body.id = BossAdds.FIRST_ID + i
		f.body.facing = Vector2.from_angle(TAU * i / SIDES)
		f.attack = spec.attacks[&"swipe"]
		_guards.append(f)


func _process(_delta: float) -> void:
	_tick += 1
	for f: BossFight in _guards:
		_script(f)
	var out: String = OS.get_environment("GTAI_BOARD_OUT")
	for i: int in 2:
		var from: int = Time.get_ticks_usec()
		_rows[i].gang(_guards, true, _tick, 1)
		_cost[i] += Time.get_ticks_usec() - from
	if SHOTS.has(_tick):
		for i: int in 2:
			_parts["%s/%d" % [SHOTS[_tick], i]] = _sprites(_rows[i])
	if _tick >= LAST:
		_tick = 0
		var each: float = 1.0 / (LAST * SIDES)
		Log.info(
			"guard_poses", "us a guard a tick: %.0f, %.0f" % [_cost[0] * each, _cost[1] * each]
		)
		_cost = [0, 0]
		if out != "":
			_save(out.path_join("parts.json"))


## Walks, winds up and waits HELD ticks at the cue, strikes, breathes, is beaten.
func _script(f: BossFight) -> void:
	var a: BossAttack = f.attack
	var cue: int = a.windup - 24
	var since: int = _tick - TELL
	f.t = since if since < cue else maxi(cue, since - HELD)
	f.state = BossFight.State.WINDUP if since >= 0 else BossFight.State.IDLE
	f.locked = f.t >= a.windup - a.lock and since >= 0
	if f.t >= a.windup:
		f.t -= a.windup
		f.state = BossFight.State.ACTIVE
		if f.t >= a.active:
			f.t -= a.active
			f.state = BossFight.State.RECOVER
			if f.t >= a.recovery:
				f.state = BossFight.State.IDLE
	if _tick >= DEAD:
		f.state = BossFight.State.DEFEATED


## Every visible sprite under `n`: [picture, columns, frame, mirrored, offset x y, transform, z].
func _sprites(n: Node, z: int = 0) -> Array[Array]:
	var out: Array[Array] = []
	for c: Node in n.get_children():
		var item: CanvasItem = c as CanvasItem
		if item == null or not item.visible:
			continue
		var at: int = item.z_index + (z if item.z_as_relative else 0)
		var s: Sprite2D = c as Sprite2D
		if s != null and s.texture != null:
			var t: Transform2D = s.global_transform
			var six: Array[float] = [t.x.x, t.x.y, t.y.x, t.y.y, t.origin.x, t.origin.y]
			var look: Array[int] = [s.hframes, s.frame, int(s.flip_h), s.vframes]
			out.append([s.texture.resource_path, look, [s.offset.x, s.offset.y], six, at, s.name])
		out.append_array(_sprites(c, at))
	return out


func _save(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(_parts)):
		Log.error("guard_poses", "cannot write %s" % path)
	get_tree().quit()
