extends Node2D
## n45 cult-walk (dev): Kronk's cultist from all eight sides through a walk, a wait with the hook
## up, a blow, a breath and a death. No fight runs: the script below says his state tick by tick.
## GTAI_BOARD_OUT=<abs dir> runs one round at once and saves parts.json there: every piece as it is
## drawn at each tick of SHOTS, so a picture can be put together without a window.
## Usage: node tools/dev/run.mjs project/dev/cult_walk/cult_walk.tscn --windowed

const SIDES: int = 8
const APART_M: float = 2.6
const PPM: float = 90.0
## Tick -> what a still there shows.
const SHOTS: Dictionary[int, String] = {
	40: "walk 1",
	45: "walk 2",
	50: "walk 3",
	55: "walk 4",
	60: "walk 5",
	65: "walk 6",
	120: "waits",
	164: "tell",
	178: "blow",
	215: "spent",
	246: "hit",
	251: "folds",
	280: "lies"
}
const STANDS: int = 70
const TELL: int = 80
const HELD: int = 36
const DEAD: int = 240
const LAST: int = 340

var _men: Array[KronkCultFigure] = []
var _fights: Array[BossFight] = []
var _parts: Dictionary[String, Array] = {}
var _tick: int = 0


func _ready() -> void:
	ViewMode.select("tilt")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var cam: Camera2D = Camera2D.new()
	cam.zoom = ViewMode.shared().zoom_of(PPM / Ink.PX_PER_M)
	add_child(cam)
	RenderingServer.set_default_clear_color(Color("#6E6464"))
	var spec: BossSpec = BossSpec.shipped(&"kronk_cultist")
	for i: int in SIDES:
		var dice: RandomNumberGenerator = RngRegistry.new(1).stream(spec.rng)
		var f: BossFight = BossFight.new(spec, dice, _home(i))
		f.body.facing = Vector2.from_angle(TAU * i / SIDES)
		f.attack = spec.attacks[&"swipe"]
		_fights.append(f)
		_men.append(KronkCultFigure.new())
	var out: String = OS.get_environment("GTAI_BOARD_OUT")
	if out != "":
		for _i: int in LAST:
			_step()
		_save(out.path_join("parts.json"))


func _home(i: int) -> Vector2:
	return Vector2(APART_M * (float(i % 4) - 1.5), APART_M * (float(floori(i / 4.0)) - 0.5) * 1.3)


func _process(_delta: float) -> void:
	_step()
	queue_redraw()


func _draw() -> void:
	for i: int in SIDES:
		if not _men[i].facing.is_zero_approx():
			KronkCult.draw(self, _men[i], _fights[i])


func _step() -> void:
	_tick = _tick % LAST + 1
	for i: int in SIDES:
		_script(_fights[i], _home(i))
		if _tick == 1:
			_men[i] = KronkCultFigure.new()
		_men[i].step(_fights[i], _tick, 1)
	if SHOTS.has(_tick):
		_parts[SHOTS[_tick]] = range(SIDES).map(_pieces)


## Walks in at his pace, winds up and waits HELD ticks at the cue, strikes, breathes, is beaten.
func _script(f: BossFight, home: Vector2) -> void:
	var a: BossAttack = f.attack
	var cue: int = a.windup - 24
	var since: int = _tick - TELL
	f.body.pos = home + f.body.facing * 3.4 / 60.0 * float(mini(_tick, STANDS) - STANDS)
	f.t = since if since < cue else maxi(cue, since - HELD)
	f.state = BossFight.State.WINDUP if since >= 0 else BossFight.State.IDLE
	if f.t >= a.windup:
		f.t -= a.windup
		f.state = BossFight.State.ACTIVE
		if f.t >= a.active:
			f.t -= a.active
			f.state = BossFight.State.RECOVER if f.t < a.recovery else BossFight.State.IDLE
	if _tick >= DEAD:
		f.state = BossFight.State.DEFEATED


## [piece, x axis, y axis, origin] of one man, metres from where he stands (px).
func _pieces(i: int) -> Array:
	var out: Array = []
	var at: Vector2 = KronkDraw.px(_fights[i].body.pos)
	for p: KronkCultFigure.Part in _men[i].parts(_fights[i].body.pos):
		var o: Vector2 = p.xf.origin - at
		out.append([p.piece, p.xf.x.x, p.xf.x.y, p.xf.y.x, p.xf.y.y, o.x, o.y])
	return out


func _save(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(_parts)):
		Log.error("cult_walk", "cannot write %s" % path)
	get_tree().quit()
