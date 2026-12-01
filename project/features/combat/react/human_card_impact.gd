class_name HumanCardImpact
extends RefCounted
## A short entry mark rides the drawn torso or shield while the floor particles scatter.
## The two layers use different projections in the tilted camera.

const TICKS: int = 9
const HUMAN: Array[StringName] = [
	&"patrol_cop", &"riot_cop", &"swat", &"contractor", &"rocket_trooper"
]


class Mark:
	var tick: int
	var direction: Vector2
	var plate: bool
	var saw: bool


## The first two rocket-flash ticks cover the actor layer. Reprint only the living struck
## human's current cell through that flash, leaving some smoke visible through his outline.
class BlastView:
	extends Node2D
	var impacts: HumanCardImpact

	func _process(_delta: float) -> void:
		if not impacts._blasts.is_empty():
			queue_redraw()

	func _draw() -> void:
		for h: Fighter in impacts._blasts.keys():
			var age: int = impacts._arena.tick - impacts._blasts[h]
			if age < 0 or age >= WeaponFxArt.BLAST_FRAMES[1] or not h.alive():
				@warning_ignore("return_value_discarded")
				impacts._blasts.erase(h)
				continue
			var card: Sprite2D = impacts._body(h)
			if card == null or card.texture == null or not card.is_visible_in_tree():
				continue
			var cell: Rect2 = card.get_rect()
			var flip: Vector2 = Vector2(-1.0 if card.flip_h else 1.0, -1.0 if card.flip_v else 1.0)
			var pose: Transform2D = global_transform.affine_inverse() * card.global_transform
			draw_set_transform_matrix(pose.translated_local(cell.get_center()).scaled_local(flip))
			var src: Rect2 = Rect2(Vector2(card.frame_coords) * cell.size, cell.size)
			draw_texture_rect_region(
				card.texture, Rect2(-cell.size * 0.5, cell.size), src, Color(1.0, 0.92, 0.8, 0.77)
			)


var _arena: CombatArena
var _host: RigHost
var _bleeds: bool
var _guns: WeaponTable
var _blasts: Dictionary[Fighter, int] = {}
var _marks: Dictionary[Fighter, Mark] = {}


func bind(arena: CombatArena, host: RigHost) -> void:
	_arena = arena
	_host = host
	_bleeds = CombatBlood.requested("noir") != "ink"
	_guns = WeaponTable.shipped()
	@warning_ignore("return_value_discarded")
	arena.wounded.connect(_wound)


func _wound(h: Fighter, weapon: StringName) -> void:
	if _host.react == null or not h.alive():
		return
	if h.machine and not (weapon == &"rocket_launcher" and RobotHitAnswer.enabled()):
		return
	if not h.machine and not accepts(h.archetype):
		return
	if weapon == &"rocket_launcher":
		_blasts[h] = _arena.tick
		return
	var saw: bool = weapon == MeleeWound.SAW
	var block: bool = weapon == MeleeLethal.BLOCK
	if not (saw or block or RiotCardShield.is_round(weapon, _guns)):
		return
	var dir: Vector2 = _arena.rivet.pos.direction_to(h.pos) if saw or block else _arena.hit_dir
	var mark: Mark = Mark.new()
	mark.tick = _arena.tick
	mark.direction = dir.normalized()
	mark.plate = (
		block
		or _host.react.shield_test(h, dir)
		or _host.react.card_shield.blocks(h, dir, weapon, _guns)
	)
	mark.saw = saw
	_marks[h] = mark


static func accepts(kind: StringName) -> bool:
	return (kind in HUMAN and HumanCardFlinch.enabled()) or HumanCardFlinch.prologue(kind)


func _body(h: Fighter) -> Sprite2D:
	if h.machine:
		var rig: CutRig = RobotShutdownFx.rig_for(_host, h.id)
		return RobotDeaths.card_of(rig) if rig != null else null
	return _host.react.card_shield.body_card(h.id)


func draw(view: Node2D) -> void:
	for h: Fighter in _marks.keys():
		var mark: Mark = _marks[h]
		var age: int = _arena.tick - mark.tick
		if not h.alive() or age < 0 or age >= TICKS:
			@warning_ignore("return_value_discarded")
			_marks.erase(h)
			continue
		var card: Sprite2D = _host.react.card_shield.body_card(h.id)
		if card == null or card.centered or not card.is_visible_in_tree():
			continue
		var entry: Vector2 = entry_of(card)
		if not entry.is_finite():
			continue
		var centre: Vector2 = view.to_local(card.to_global(entry))
		var point: Vector2 = centre - mark.direction * (5.0 if mark.plate else 2.0)
		if mark.saw:
			point.y += 6.0
		_stamp(view, point, mark, age)


## In an upright fall frame the boots sit at the centre of the much wider fall sheet.
## The torso sits in its upper third. Release the mark when the body lands.
static func entry_of(card: Sprite2D) -> Vector2:
	var rect: Rect2 = card.get_rect()
	if not card.texture.resource_path.ends_with("_fall.png"):
		return rect.get_center()
	if card.frame_coords.y > 1:
		return Vector2.INF
	var height: float = (
		0.26 if card.texture.resource_path.ends_with("rocket_trooper_fall.png") else 0.32
	)
	var p: Vector2 = rect.position + rect.size * Vector2(0.5, height)
	for shift: float in [0.0, -0.10, 0.10, -0.20, 0.20]:
		var probe: Vector2 = p + Vector2(shift * rect.size.x, 0.0)
		if card.is_pixel_opaque(probe):
			return probe
	return Vector2.INF


## Two converging fractures on a slab. On cloth the edge opens on impact and wells dark red.
func _stamp(view: Node2D, at: Vector2, mark: Mark, age: int) -> void:
	var size: float = 1.0 - 0.45 * age / float(TICKS)
	var across: Vector2 = mark.direction.orthogonal()
	var slash: Vector2 = (across * 0.8 - mark.direction * 0.6) * size
	var length: float = 6.0 if mark.saw else 3.8
	var end: Vector2 = at + slash * length
	var start: Vector2 = at - slash * length
	view.draw_line(start, end, Ink.INK, 3.2 * size, true)
	var colour: Color = Ink.CREAM if mark.plate or not _bleeds else KillMarkArt.BLOOD
	view.draw_line(start, end, colour, 1.8 * size, true)
	if mark.plate:
		view.draw_line(at, at + mark.direction * 4.0 * size, Ink.CREAM, 1.4 * size, true)
	elif age < 3:
		view.draw_circle(at, 2.0 * size, Ink.CREAM)
