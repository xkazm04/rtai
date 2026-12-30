class_name KronkLegPose
extends RefCounted
## n40 bossart (render only, `--bossart-n40`): Kronk's own legs have poses, not only a walk
## (gtai-art/n40-bossart-kronk: generated, one image per view, four poses each, fitted to the
## walk sheet's feet). The duel's state picks one; &"" keeps the walk cycle:
## - WIDE: a planted straddle, knees out. His aim is fixed for a slam (the magnet's hitch), the
##   pull or the stomp's drop, he strikes with them, or a hit glanced off his brace.
## - LIFT: the stomp's tell, one stamp foot raised under the hip.
## - LUNGE: the jab and the hurl's strike, one leg far forward. (The sweep and the backhand
##   are swung from WIDE feet; their tells walk. The lurch gathers in a CROUCH and lands WIDE.)
## What Rivet's defence does to him, each its own (the second set, cycle 5):
## - STUMBLE: a parry turned his blow and he reels back (KronkPress.reel), off balance;
## - HEELS: a perfect parry threw him back, both feet skidding up on their heels;
## - BUCKLE: the counter-strike folded him onto one knee;
## - KNEEL: his stance broke (DOWN), both knees on the street;
## - CROUCH: a hit glanced off his brace, he squats behind his thigh plates.
## A blow's pose stays through his recovery while he stands (the magnet still in the ground, the
## claw still out): spent and planted, the punish window has a body. A pose is a whole 288 px
## cell of the walk sheet's layout (a 1440 x 288 strip, the five views), drawn unsheared: the
## feet are planted, so a pose gives way to the walk while he moves.

const WIDE: StringName = &"wide"
const LIFT: StringName = &"lift"
const BUCKLE: StringName = &"buckle"
const LUNGE: StringName = &"lunge"
const STUMBLE: StringName = &"stumble"
const HEELS: StringName = &"heels"
const KNEEL: StringName = &"kneel"
const CROUCH: StringName = &"crouch"
const NAMES: Array[StringName] = [WIDE, LIFT, BUCKLE, LUNGE, STUMBLE, HEELS, KNEEL, CROUCH]
const PATH: String = "res://features/bosses/kronk/art/kronk_legs_%s.png"
## The blows that plant him once the aim locks, and their strike.
const PLANT_ROWS: Array[StringName] = [
	&"magnet_slam", &"magnet_slam_slow", &"magnet_slam_twin", &"magnet_pull", &"stomp"
]
const LUNGE_ROWS: Array[StringName] = [&"claw_jab", &"scrap_hurl"]
## The swings: their tell tracks him on walking legs, the swing itself is thrown from planted feet.
const SWING_ROWS: Array[StringName] = [&"crane_sweep", &"claw_back"]
## A perfect parry's throw shows this long before what it bought him (down, his reel).
const THROWN_TICKS: int = 14
## Above this drawn speed (m/s) a planted pose would slide: the walk shows instead.
const STILL_MPS: float = 0.6

static var _sheets: Dictionary[StringName, Texture2D] = {}


## The leg pose the fight shows now; &"" = the walk. `moving_mps`: the drawn body's speed.
static func of(f: BossFight, stance: BossStance, moving_mps: float = 0.0) -> StringName:
	if f == null or not BossArtN40.on():
		return &""
	var hurt: StringName = _hurt(f, stance)
	if hurt != &"":
		return hurt  # thrown, he slides: these poses go with the slide
	var pose: StringName = _bound(f)
	pose = _blow(f) if pose == &"" else pose
	if pose == &"" and BossHurt.guarding(f):
		pose = CROUCH
	var lunging: bool = pose == LUNGE and f.state == BossFight.State.ACTIVE
	if moving_mps > STILL_MPS and not lunging:
		return &""  # planted feet would skate: the walk (a blow's pose lasts until he moves on)
	return pose


static func _hurt(f: BossFight, stance: BossStance) -> StringName:
	if BossHurt.counter_age(f) >= 0:
		return BUCKLE
	var perfect: int = BossHurt.perfect_age(f)
	if perfect >= 0 and perfect < THROWN_TICKS:
		return HEELS  # the throw first, even when the shared opening puts him down after it
	if f.state == BossFight.State.DOWN:
		return KNEEL
	return STUMBLE if KronkTrunk.is_broken(f, stance) else &""


## The lurch: he gathers himself low (CROUCH) before the bound and lands on spread feet (WIDE).
static func _bound(f: BossFight) -> StringName:
	var m: KronkMoves = f.moves as KronkMoves
	if m == null:
		return &""
	if m.stride.lurch == KronkStride.Lurch.CROUCH:
		return CROUCH
	return WIDE if m.stride.lurch == KronkStride.Lurch.LAND else &""


static func _blow(f: BossFight) -> StringName:
	if f.attack == null:
		return &""
	var id: StringName = f.attack.id
	if f.state == BossFight.State.WINDUP:
		if id == &"stomp":
			return LIFT
		if KronkWind.swings(f):  # n45: he plants himself to wind up
			return WIDE if KronkWind.wound(f) > 0.5 else &""
		return WIDE if id in PLANT_ROWS and _locked(f) else &""
	var spent: bool = f.state == BossFight.State.RECOVER and f.t >= 0
	if f.state != BossFight.State.ACTIVE and not spent:
		return &""
	if id in LUNGE_ROWS:
		return LUNGE
	return WIDE if id in PLANT_ROWS or id in SWING_ROWS else &""


## His aim is fixed: a crane row's hunting ring has hitched (KronkPoses.hitch_at, the magnet's
## "move now"; such a row reads locked from its first tick), any other row's aim is locked.
static func _locked(f: BossFight) -> bool:
	var lock: int = KronkPoses.hitch_at(f)
	return f.t >= lock if lock > 0 else f.locked


## The strip for a pose, or null when its art is missing (the walk then shows).
static func sheet(pose: StringName) -> Texture2D:
	if pose == &"":
		return null
	if not _sheets.has(pose):
		var path: String = PATH % pose
		_sheets[pose] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _sheets[pose]


## Draws the trunk's leg pose cell (the view's column of the strip) whole, then his trunk on its
## hip; false (nothing drawn) without his own legs and trunk.
static func draw(trunk: KronkTrunk, ci: CanvasItem, src: Rect2, dst: Rect2) -> bool:
	if trunk.legs == null or trunk.torso == null:
		return false
	if trunk.transfer != null:
		trunk.transfer.draw_pass(trunk, ci, dst)
		return true
	var n: float = trunk.leg_pose.get_size().x
	var u0: float = (src.end.x if trunk.flip else src.position.x) / n
	var u1: float = (src.position.x if trunk.flip else src.end.x) / n
	var c: Color = trunk.shade
	var uv: PackedVector2Array = [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1)]
	var tr: Vector2 = Vector2(dst.end.x, dst.position.y)
	var bl: Vector2 = Vector2(dst.position.x, dst.end.y)
	# a negative rect draws nothing, so the flip is in the uvs
	ci.draw_polygon([dst.position, tr, dst.end, bl], [c, c, c, c], uv, trunk.leg_pose)
	var hip_y: float = lerpf(dst.position.y, dst.end.y, KronkTrunk.HIP_K) + trunk.dip_px
	trunk.torso_on(ci, Vector2(dst.get_center().x, hip_y), dst.size.x / KronkTrunk.SHEET_CELL)
	return true
