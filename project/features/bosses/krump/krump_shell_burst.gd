class_name KrumpShellBurst
extends RefCounted
## n45 krump-call (render only): a shell of Krump's airstrike bursts as the game's other shells do
## (WeaponFxArt's blast, debris and scorch), never wider than the shadow that announced it, instead
## of a bare cream disc. Dust runs out over the floor to the edge of what the shell really hits.
## It follows the shells itself, so a burst is not lost when a frame carries more than one tick.

const LIVES: int = FightAreas.VFX_KEEP_TICKS
const DUST_TICKS: float = 16.0
const PUFFS: int = 14
## The game's blast is drawn as a hand rocket's, a small star in a wide ring, from this radius on.
const MOST_M: float = FightScorch.MIN_BLAST_M - 0.01


class Burst:
	extends RefCounted
	var at: Vector2 = Vector2.ZERO
	var reach: float = 0.0
	var tick: int = 0


var bursts: Array[Burst] = []
var _now: int = 0
## The shells on their way, and the airstrike's own first one (INF: none).
var _told: Array[KrumpStrikes.Shell] = []
var _own: Vector2 = Vector2.INF
var _colour: WeaponFxColour = null
## The earth it throws up under --shell-shadow-n45 (null: off).
var _big: KrumpShellFall = null


## Null with both switches off. `floor_node`: what he draws his floor on; it owns the colour canvas.
static func make(floor_node: CanvasItem, big: KrumpShellFall = null) -> KrumpShellBurst:
	if not KrumpCall.on() and big == null:
		return null
	var b: KrumpShellBurst = KrumpShellBurst.new()
	b._big = big
	b._colour = WeaponFxColour.attach(floor_node, WeaponFxArt.art().fx_colour_dir)
	if b._colour != null:
		var errs: Error = floor_node.tree_exiting.connect(b._colour.release)
		if errs != OK:
			Log.error("krump", "the shells' colour canvas is not released")
	return b


## Once a frame, before they are drawn.
func step(f: BossFight, s: KrumpStrikes) -> void:
	_now = f.now()
	for shell: KrumpStrikes.Shell in _told:
		if shell.left <= 0:  # it came down (those cleared by the eject never do)
			_add(shell.at, s.table.strike_radius_m)
	_told = s.shells.filter(func(x: KrumpStrikes.Shell) -> bool: return x.wait <= 0)
	var mine: bool = f.attack != null and f.attack.id == KrumpMoves.AIRSTRIKE
	if mine and f.state == BossFight.State.WINDUP:
		_own = f.origin
	elif mine and f.state == BossFight.State.ACTIVE and _own != Vector2.INF:
		_add(f.origin, f.attack.radius_m)
		_own = Vector2.INF
	elif f.state != BossFight.State.ACTIVE:
		_own = Vector2.INF
	bursts = bursts.filter(func(b: Burst) -> bool: return _now - b.tick < LIVES)


## How wide (m, its radius) a shell with this reach bursts.
static func core_m(reach: float) -> float:
	return minf(reach * KrumpTells.SHADOW_K, MOST_M)


func draw(ci: CanvasItem) -> void:
	if _colour != null:
		_colour.begin(ci.material as ShaderMaterial)
	var was: WeaponFxColour = WeaponFxArt.colour
	WeaponFxArt.colour = _colour
	for b: Burst in bursts:
		if _big != null:
			_big.throw(ci, b, _now - b.tick)
		_dust(ci, b)
		@warning_ignore("return_value_discarded")
		WeaponFxArt.blast(ci, Vector3(b.at.x, b.at.y, core_m(b.reach)), _now - b.tick)
	WeaponFxArt.colour = was


func _add(at: Vector2, reach: float) -> void:
	var b: Burst = Burst.new()
	b.at = at
	b.reach = reach
	b.tick = _now
	bursts.append(b)


func _dust(ci: CanvasItem, b: Burst) -> void:
	var k: float = (_now - b.tick) / DUST_TICKS
	if k >= 1.0:
		return
	var run: float = 1.0 - (1.0 - k) * (1.0 - k)
	var r: float = lerpf(core_m(b.reach) * 0.6, b.reach, run) * KrumpDraw.PX
	for i: int in PUFFS:
		var out: Vector2 = Vector2.from_angle(TAU * float(i) / PUFFS + b.at.x)
		var size: float = (0.16 + 0.1 * float(i % 3)) * (0.6 + run) * KrumpDraw.PX
		var fill: Color = Color(KrumpFloor.DUST, 0.75 * (1.0 - k))
		ci.draw_circle(KrumpDraw.px(b.at) + out * (r - size), size, fill)
