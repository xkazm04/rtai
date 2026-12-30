class_name KronkCult
extends Node
## n45 (`--cult-walk-n45`, render only): Kronk's cultists as bodies of their own (KronkCultFigure)
## in place of KronkCultistView's one sliding card: they hobble in with their boots on the ground,
## raise the hook, strike, fold, and lie where they were beaten. They are drawn on two layers of
## their own, behind Kronk and before him, so his soot (KronkSeen) is not on them: theirs is
## thinner, or they are one more heap of scrap.

const FLAG: String = "--cult-walk-n45"
const SHEET: StringName = &"cultist_parts"
const PAINT: Dictionary[StringName, float] = {&"lum_k": 0.7, &"rust": 0.9, &"edge": 0.12}
const CHAIN_K: float = 0.75
## The hook is the brightest thing on him: it tells the blow.
const GLEAM: float = 1.22
const SHADE: Color = Color(KronkDraw.INK, 0.28)

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1

var view: KronkBodyView = null
var men: Dictionary[int, KronkCultFigure] = {}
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
	for n: Node2D in _layers:
		n.queue_redraw()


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
		draw(ci, men[f.body.id], f)


static func draw(ci: CanvasItem, man: KronkCultFigure, f: BossFight) -> void:
	var tex: Texture2D = KronkArt.tex(SHEET)
	var see: float = man.alpha()
	var r: float = f.body.radius_m * KronkDraw.PX * (1.1 if man.down < 0 else 1.4)
	ci.draw_circle(KronkDraw.px(f.body.pos), r, Color(SHADE, SHADE.a * see))
	var size: float = KronkCultFigure.TALL / KronkCultMarks.TALL
	for p: KronkCultFigure.Part in man.parts(f.body.pos):
		var k: float = size * (CHAIN_K if p.piece == &"chain" else 1.0)
		var box: Rect2 = KronkCultMarks.BOX[p.piece]
		ci.draw_set_transform_matrix(p.xf.scaled_local(Vector2(k, k)))
		var at: Rect2 = Rect2(-KronkCultMarks.PIVOT[p.piece], box.size)
		var lit: float = GLEAM if p.piece == &"hook" else 1.0
		ci.draw_texture_rect_region(tex, at, box, Color(lit, lit, lit, see))
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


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
