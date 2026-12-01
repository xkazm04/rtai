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


var _arena: CombatArena
var _host: RigHost
var _bleeds: bool
var _guns: WeaponTable
var _marks: Dictionary[Fighter, Mark] = {}


func bind(arena: CombatArena, host: RigHost) -> void:
	_arena = arena
	_host = host
	_bleeds = CombatBlood.requested("noir") != "ink"
	_guns = WeaponTable.shipped()
	@warning_ignore("return_value_discarded")
	arena.wounded.connect(_wound)


func _wound(h: Fighter, weapon: StringName) -> void:
	if _host.react == null or not h.alive() or h.machine or h.archetype not in HUMAN:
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
		var centre: Vector2 = view.to_local(card.to_global(card.get_rect().get_center()))
		var point: Vector2 = centre - mark.direction * (5.0 if mark.plate else 2.0)
		if mark.saw:
			point.y += 6.0
		_stamp(view, point, mark, age)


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
