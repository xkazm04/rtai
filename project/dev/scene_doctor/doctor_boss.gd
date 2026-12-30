class_name DoctorBoss
extends RefCounted
## The boss and his adds as they are drawn. Each boss view draws its own way, so each is asked its
## own way; the pose that counts is the one the legs are in. Reads only, steps nothing.

## A blow of Rivet's moves a boss this long (ticks): his share of a push is eased out by then.
const SHOVED_TICKS: int = 20
## Kronk holds his stance foot on the sole line by shearing: this much shear is a leg that moved.
const SHEAR_STEP_M: float = 0.15

var view: BossView = null


## The fight whose body is fighter `id`: the boss's own, or an add's; null for anybody else.
func fight_of(id: int) -> BossFight:
	if view == null or not is_instance_valid(view) or view.fight == null:
		return null
	if view.fight.body.id == id:
		return view.fight
	for f: BossFight in view.adds.fights if view.adds != null else []:
		if f.body.id == id:
			return f
	return null


func name_of(id: int) -> String:
	var boss: String = String(view.fight.spec.id)
	return boss if id == view.fight.body.id else "%s's add" % boss


## Attacking, staggered, shoved, in the air or riding his car: no legs owe the ground anything.
func busy(h: Fighter, tick: int) -> bool:
	var f: BossFight = fight_of(h.id)
	if f.state != BossFight.State.IDLE or tick - h.hurt_tick < SHOVED_TICKS:
		return true
	if f != view.fight:
		return false
	var kronk: KronkBodyView = view as KronkBodyView
	if kronk != null and kronk.moves() != null:
		return kronk.moves().stride.airborne() > 0.0
	var krump: KrumpBodyView = view as KrumpBodyView
	if krump != null and krump.moves() != null:
		return krump.moves().gait.pose == KrumpGait.Pose.AIR
	var torque: TorqueBodyView = view as TorqueBodyView
	if torque != null and torque._card != null:  # a bound or a slide is one drawing on purpose
		return torque._card.gait.kind != TorqueGait.Kind.PROWL
	return view is KingBodyView and KingBeats.riding(f)


## King's gang rides his car before it fights: no fighters yet, but in the picture, and the same
## bodies a moment later (else each would be "suddenly there").
func riders() -> Array[DoctorThing]:
	var out: Array[DoctorThing] = []
	if not view is KingBodyView or not is_instance_valid(view):
		return out
	var rigs: KingRigs = (view as KingBodyView)._rigs
	for i: int in KingRigs.RIDERS.size() if rigs != null else 0:
		var rig: CutRig = rigs._rigs.get(KingRigs.RIDER_ID + i)
		if rig == null or not rig.is_visible_in_tree():
			continue
		var at: Vector2 = rig.position / BossView.INK_PX_PER_M
		var t: DoctorThing = DoctorThing.person("rider %d" % i, "king's rider", at)
		t.busy = true
		t.alive = not rig.dead  # n45: shaken off, he lies and sinks away like a beaten guard
		t.fades = rig.dead
		t.pose = DoctorPose.of_rig(rig)
		out.append(t)
	return out


## The drawing fighter `id` is in now as one number; 0 = this view's way of drawing is unknown.
func pose(id: int) -> int:
	if view is KronkBodyView:
		return _kronk(view as KronkBodyView, id)
	if view is KrumpBodyView:
		return _krump(view as KrumpBodyView, id)
	if view is KingBodyView:
		return _king(view as KingBodyView, id)
	if view is TorqueBodyView:
		return _torque(view as TorqueBodyView, id)
	return 0


static func _torque(v: TorqueBodyView, id: int) -> int:
	if id != v.fight.body.id:
		return 0
	if v._card != null and v._card.is_visible_in_tree():
		return DoctorPose.of_sprite(v._card)
	return DoctorPose.of_rig(v._rig)


## King and his gang on foot stand on a drawn legs card beside the bust; without one, the rig.
static func _king(v: KingBodyView, id: int) -> int:
	var rigs: KingRigs = v._rigs
	var rig: CutRig = rigs._rigs.get(id) if rigs != null else null
	if rig == null:
		return 0
	if rig.head_card != null:
		var beside: Node = rig.head_card.get_parent()
		var legs: Sprite2D = beside.get_node_or_null(NodePath(KingLegsCard.NAME)) as Sprite2D
		if legs != null and legs.is_visible_in_tree():
			return DoctorPose.of_sprite(legs)
	return DoctorPose.of_rig(rig)


## Kronk is one walk cell and a trunk over it; a cultist is one painted card for good, or under
## --cult-walk-n45 a body whose boots step.
static func _kronk(v: KronkBodyView, id: int) -> int:
	if id != v.fight.body.id:
		if v._cult != null:
			return v._cult.look(id)
		var art: Texture2D = KronkArt.tex(&"cultist")
		return maxi(1, hash([art.get_rid().get_id() if art != null else 0, "cultist"]))
	var shear: Vector2 = (v._gait.shear_m / SHEAR_STEP_M).round()
	var column: int = KronkBodyView.column(v.fight.body.facing)
	var flip: bool = v.fight.body.facing.x < -0.3
	return maxi(1, hash([v._gait.frame(), column, flip, v._trunk.pose, shear]))


## The suit's sheet cell, or once he is out of it the general's row and step.
static func _krump(v: KrumpBodyView, id: int) -> int:
	var m: KrumpMoves = v.moves()
	if id != v.fight.body.id or m == null:
		return 0
	var facing: Vector2 = v.fight.body.facing
	var cell: Vector2i = KrumpSuitSheet.cell(v.fight, m.gait.frame(), false)
	if m.ejected:
		var moving: bool = m.gait.pose != KrumpGait.Pose.STAND
		var near: float = v.fight.brain.seen.dist if v.fight.brain != null else INF
		cell = Vector2i(KrumpGeneral.row(v.fight, m.fence, near, moving), m.gait.frame())
	return maxi(1, hash([m.ejected, cell, KrumpBodyView.column(facing), facing.x < 0.0]))
