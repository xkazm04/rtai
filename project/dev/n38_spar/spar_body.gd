class_name SparBody
extends BossView
## A generated door carrier at the same scale as Rivet. Pose a proxy so a shoulder turn
## can show the edge of the door without moving the real aim, guard or locked hit.

const FRONT_Z: int = 40
const CARD_ID: StringName = &"shield_robot"
const BRACE: int = 1
const PUSH: int = 2
const TUCK: int = 3

var _cast: Node2D = Node2D.new()
var _card: CastFarCard = CastFarCard.new()
var _shadow: CardContactShadow
var _pose: CastCardPose = CastCardPose.new()
var _proxy: Fighter = Fighter.new()
var _base_z: int = 0


func _ready() -> void:
	_base_z = z_index
	_cast.scale = Vector2.ONE * (INK_PX_PER_M / SimConst.PX_PER_M)
	add_child(_cast)
	_cast.add_child(_card)
	_shadow = CardContactShadow.mount(_card)
	_pose.actor_id = fight.body.id
	_pose.opens_on_hit = false
	_proxy.id = fight.body.id
	_proxy.max_hp = fight.body.max_hp


func _process(_delta: float) -> void:
	super._process(0.0)
	var b: Fighter = fight.body
	z_index = _base_z + (FRONT_Z if b.pos.y > arena.rivet.pos.y else 0)
	_pose.sheets = CastCards.current(CARD_ID)
	if _pose.sheets == null:
		_pose.sheets = CastCards.shipped().lookup(CARD_ID, "p70")
	var moving: bool = _pose.previous.is_finite() and _pose.previous != b.pos
	_pose.travel(b.pos)
	_proxy.pos = b.pos
	_proxy.hp = b.hp
	_proxy.hurt_tick = b.hurt_tick
	_proxy.hurt_dir = b.hurt_dir
	_proxy.facing = b.facing.rotated(turn(fight))
	_pose.attack = row(fight)
	_card.draw_pose(_pose, _proxy, moving, fight.now())
	_card.scale = (
		Vector2.ONE * FoeShieldCardView.HEIGHT_M * SimConst.PX_PER_M / FoeShieldCardView.BODY_PX
	)
	_shape()
	_shadow.follow(_card, b.pos * SimConst.PX_PER_M)
	var spring: SparMoves = fight.moves as SparMoves
	_card.sync_tint(not spring.braced and b.alive() and fight.now() - b.hurt_tick < 3)


static func row(f: BossFight) -> int:
	match f.state:
		BossFight.State.WINDUP:
			if f.attack.id == SparMoves.DRIVE:
				return TUCK
			if f.attack.id == SparMoves.HOLD and not f.locked:
				return 0
			return BRACE
		BossFight.State.ACTIVE:
			return PUSH
		BossFight.State.DOWN:
			return TUCK
		BossFight.State.RECOVER:
			if f.t < 6:
				return TUCK
	return -1


static func turn(f: BossFight) -> float:
	var spring: SparMoves = f.moves as SparMoves
	if f.state == BossFight.State.DOWN:
		return spring.side * PI * 0.72
	if f.attack == null or f.attack.id != SparMoves.HINGE:
		return 0.0
	if f.state == BossFight.State.WINDUP:
		return spring.side * PI * 0.5 * smoothstep(0.0, 14.0, f.t)
	if f.state == BossFight.State.ACTIVE:
		return spring.side * PI * (0.5 - float(f.t) / float(f.attack.active))
	return 0.0


func _shape() -> void:
	var b: Fighter = fight.body
	var k: float = 1.0
	var lean: float = 0.0
	var tint: Color = Color.WHITE
	if fight.state == BossFight.State.WINDUP:
		var u: float = smoothstep(0.0, 14.0, fight.t)
		if fight.attack.id == SparMoves.DRIVE:
			k -= 0.31 * u
			lean = 0.22 * b.facing.x * u
		elif fight.attack.id == SparMoves.HOLD:
			k += 0.24 * u
			lean = -0.3 * b.facing.x * u
			tint = tint.lerp(DuelParry.UNPARRYABLE, 0.35)
		else:
			lean = -0.22 * b.facing.x * u
		if fight.locked:
			tint = tint.lerp(INK_VERMILION, 0.4)
	elif fight.state == BossFight.State.DOWN:
		k = 0.64
		lean = 0.33 * (fight.moves as SparMoves).side
	elif fight.state == BossFight.State.ACTIVE:
		lean = 0.24 * b.facing.x
	_card.rotation = lean
	_card.scale *= Vector2(2.0 - k, k)
	_card.modulate = tint


func take_row() -> Dictionary:
	return {
		"pose": String(fight.attack.id) if fight.attack != null and _pose.attack >= 0 else "",
		"open": fight.state == BossFight.State.DOWN,
		"locked": fight.locked,
		"braced": (fight.moves as SparMoves).braced,
	}


func _draw() -> void:
	pass
