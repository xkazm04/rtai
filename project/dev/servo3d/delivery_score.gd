class_name DeliveryScore
extends RefCounted
## Timing in fixed ticks. A route is selected once, on phase entry.

var boss_hp: int
var break_limit: int
var burst_damage: int
var dash_ticks: int
var guard_ticks: int
var player_hp: int
var radius: float
var return_damage: int
var slam_damage: int
var slam_range: float
var speed: float
var moves: Dictionary[StringName, Move] = {}


func _init() -> void:
	var t: DataTable = DataTable.open("res://data/tables/servo3d.json", "gtai.servo3d/1")
	boss_hp = t.integer(t.raw, "boss_hp")
	break_limit = t.integer(t.raw, "break_limit")
	burst_damage = t.integer(t.raw, "burst_damage")
	dash_ticks = t.integer(t.raw, "dash_ticks")
	guard_ticks = t.integer(t.raw, "guard_ticks")
	player_hp = t.integer(t.raw, "player_hp")
	radius = t.num(t.raw, "radius")
	return_damage = t.integer(t.raw, "return_damage")
	slam_damage = t.integer(t.raw, "slam_damage")
	slam_range = t.num(t.raw, "slam_range")
	speed = t.num(t.raw, "speed")
	for row: Dictionary in t.array(t.raw, "steps"):
		var move: Move = Move.new()
		move.id = StringName(t.text(row, "id"))
		move.damage = t.integer(row, "damage")
		move.reach = t.num(row, "radius")
		move.recovery = t.integer(row, "recovery")
		move.tell = t.integer(row, "tell")
		moves[move.id] = move
	assert(t.ok() and moves.size() == 3, str(t.errors()))


class Move:
	var id: StringName
	var damage: int
	var reach: float
	var recovery: int
	var tell: int
