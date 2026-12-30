class_name KronkCult
extends Node
## n45 (`--cult-walk-n45`, render only): Kronk's cultists as bodies of their own (KronkCultFigure)
## in place of KronkCultistView's one sliding card: they hobble in with their boots on the ground,
## raise the hook, strike, fold, and lie where they were beaten. They are drawn on two layers of
## their own, behind Kronk and before him, so his soot (KronkSeen) is not on them: theirs is
## thinner, or they are one more heap of scrap. Bronze is Rivet's alone, so beside a Kronk of soot
## they are dirty cloth and iron with a pale steel hook. While one strikes from behind Kronk, the
## giant is drawn thin over him (veil()).

const FLAG: String = "--cult-walk-n45"
const SHEET: StringName = &"cultist_parts"
const PAINT: Dictionary[StringName, float] = {
	&"lum_k": 0.64, &"rust": 0.2, &"edge": 0.2, &"warm_lo": 0.72, &"warm_hi": 0.85
}
const CHAIN_K: float = 0.75
## The hook is the brightest thing on him: it tells the blow.
const GLEAM: float = 1.22
const GLEAM_STEEL: float = 1.7
## How thin Kronk is drawn over one who strikes behind him (the share of KronkCarriage.SEE_THROUGH),
## and how fast it comes and goes (a tick).
const THIN: float = 2.0
const THIN_STEP: float = 0.12
const SHADE: Color = Color(KronkDraw.INK, 0.28)

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1

var view: KronkBodyView = null
var men: Dictionary[int, KronkCultFigure] = {}
var gleam: float = GLEAM
## n45 --cult-apart-n45: a pale edge on him who stands before something as dark. Null with it off.
var edge: KronkCultEdge = KronkCultEdge.make()
var _thin: float = 0.0
var _layers: Array[Node2D] = []


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## Null and nothing touched when off.
static func attach(to: KronkBodyView, ground: Node2D) -> KronkCult:
	if not on() or KronkArt.tex(SHEET) == null:
		return null
	var c: KronkCult = KronkCult.new()
	c.name = &"kronk_cult"
	c.view = to
	c.gleam = GLEAM_STEEL if KronkSeen.on() else GLEAM
	c._layer(ground, true)
	c._layer(to, false)
	to.add_child(c)
	return c


func _layer(under: Node2D, behind: bool) -> void:
	var n: Node2D = Node2D.new()
	n.material = KronkSeen._paint(PAINT) if KronkSeen.on() else null
	under.add_child(n)
	var err: Error = n.draw.connect(_draw_side.bind(n, behind))
	assert(err == OK)
	_layers.append(n)


## `ticks` sim ticks on: every cultist, standing or beaten.
func step(ticks: int) -> void:
	for f: BossFight in view.adds.fights if view.adds != null else []:
		if not men.has(f.body.id):
			men[f.body.id] = KronkCultFigure.new()
		men[f.body.id].step(f, view.fight.now(), ticks)
	if edge != null:
		edge.step(view.fight, view.adds.fights, ticks)
	_thin = move_toward(_thin, _struck_over(), THIN_STEP * float(ticks))
	for n: Node2D in _layers:
		n.queue_redraw()


## 0 .. THIN: how much Kronk is drawn see-through, 1 for a Rivet behind him, more for a striker.
static func veil(of: KronkBodyView) -> float:
	return maxf(of.hides_rivet(), of._cult._thin * THIN if of._cult != null else 0.0)


## 0..1: how much of a cultist who strikes now stands behind Kronk's drawing.
func _struck_over() -> float:
	var most: float = 0.0
	for f: BossFight in view.adds.fights if view.adds != null else []:
		if KronkCultPose.mood(f) in [KronkCultPose.Mood.TELL, KronkCultPose.Mood.BLOW]:
			most = maxf(most, KronkCarriage.hides(view.fight, f.body.pos))
	return most


## Those farther up the floor than Kronk, or the others, the farthest first.
func _draw_side(ci: Node2D, behind: bool) -> void:
	if view.fight == null or view.adds == null:
		return
	var line: float = view.fight.body.pos.y
	var list: Array[BossFight] = []
	for f: BossFight in view.adds.fights:
		if men.has(f.body.id) and men[f.body.id].alpha() > 0.0:
			if (f.body.pos.y < line) == behind:
				list.append(f)
	list.sort_custom(func(a: BossFight, b: BossFight) -> bool: return a.body.pos.y < b.body.pos.y)
	for f: BossFight in list:
		if edge != null:
			edge.draw(ci, men[f.body.id], f)
		draw(ci, men[f.body.id], f, gleam)


static func draw(ci: CanvasItem, man: KronkCultFigure, f: BossFight, shine: float = GLEAM) -> void:
	var tex: Texture2D = KronkArt.tex(SHEET)
	var see: float = man.alpha()
	var r: float = f.body.radius_m * KronkDraw.PX * (1.1 if man.down < 0 else 1.4)
	ci.draw_circle(KronkDraw.px(f.body.pos), r, Color(SHADE, SHADE.a * see))
	for p: KronkCultFigure.Part in man.parts(f.body.pos):
		var lit: float = shine if p.piece == &"hook" else 1.0
		piece(ci, tex, p, Vector2.ZERO, Color(lit, lit, lit, see))
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## One part from `tex`, laid out as the sheet is, `off` px beside its place. Leaves its transform.
static func piece(
	ci: CanvasItem, tex: Texture2D, p: KronkCultFigure.Part, off: Vector2, tint: Color
) -> void:
	var k: float = KronkCultFigure.TALL / KronkCultMarks.TALL
	k *= CHAIN_K if p.piece == &"chain" else 1.0
	var box: Rect2 = KronkCultMarks.BOX[p.piece]
	ci.draw_set_transform_matrix(p.xf.scaled_local(Vector2(k, k)).translated(off))
	var at: Rect2 = Rect2(-KronkCultMarks.PIVOT[p.piece], box.size)
	ci.draw_texture_rect_region(tex, at, box, tint)


## The drawing cultist `id` is in as one number (the scene doctor's question); 0 = not drawn here.
func look(id: int) -> int:
	if not men.has(id):
		return 0
	var m: KronkCultFigure = men[id]
	return maxi(1, hash([m.column(), m.mirrored(), m.feet.swing, floori(m.feet.k * 4.0), m.down]))


## Every cultist's row for a take's probe: [id, state, ticks in it, x, y (m), then for either boot
## where its sole is drawn (m) and 1 when it stands]. The old card stands where he is.
static func row(v: KronkBodyView) -> Array[Array]:
	var out: Array[Array] = []
	for f: BossFight in v.adds.fights if v.adds != null else []:
		var at: Vector2 = f.body.pos
		var line: Array = [f.body.id, f.state, f.t, at.x, at.y]
		var man: KronkCultFigure = v._cult.men.get(f.body.id) if v._cult != null else null
		var soles: Array[Vector2] = [at, at]
		if man != null:
			soles = man.soles(at)
		for i: int in soles.size():
			var stands: bool = man == null or man.feet.high[i] <= 0.0 and man.feet.swing != i
			line.append_array([soles[i].x, soles[i].y, int(stands)])
		out.append(line)
	return out
