class_name TorqueWeight
extends RefCounted
## n43 weight (render only, --weight-n43): Torque's walk, attack and act cells as one body: his
## head, the pack, both gun arms and his boots travel from one drawing to the next (PoseCarry).
## Called when TorqueCard has placed the card of this tick, lean and squash and all. His walk's
## own cells are the gait's; from the moment he sets for a blow the carry has him.

var _body: WeightedCard = WeightedCard.new(&"torque")


func follow(card: TorqueCard, f: BossFight) -> void:
	if not WeightFlag.on() or card.texture == null:
		return
	var ground: Vector2 = Vector2.ZERO
	var parent: Node2D = card.get_parent() as Node2D
	if parent != null:
		ground = parent.global_transform * (f.body.pos * SimConst.PX_PER_M)
	var d: PoseDrawing = PoseDrawing.of_sprite(card, ground)
	d.stepping = card.pose.sheets != null and d.path == card.pose.sheets.walk
	var hurt: bool = TorqueActs.hurt_act(f) != TorqueActs.Act.NONE
	_body.step(card, d, f.now(), PoseBeat.of(f, hurt), _ahead(card, d, f))


## The strike's cell on the last ticks of its tell, laid where he stands now.
static func _ahead(card: TorqueCard, d: PoseDrawing, f: BossFight) -> PoseDrawing:
	if not PoseBeat.sets_out(f) or f.attack.damage <= 0.0:
		return null
	var attack: String = card.pose.sheets.attack
	if d.path != attack and d.path != TorqueTells.SHEET:
		return null
	var moves: TorqueMoves = f.moves as TorqueMoves
	if moves != null and moves.squaring_up(f):
		return null  # he shows the rear pose until he has squared up, blow or no blow
	var next: Vector2i = Vector2i(d.cell.x, TorqueCard.REACH)
	if d.path == attack:
		return d.other(next)
	var tall: float = PoseMarks.of(d.path).cell.y - PoseMarks.of(attack).cell.y
	var blow: PoseDrawing = d.other(next, StreetStrips.get_tex(attack))
	blow.place *= Transform2D(0.0, Vector2(0.0, tall))  # both stand on the same boot line
	return blow
