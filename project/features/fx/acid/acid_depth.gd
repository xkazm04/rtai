class_name AcidDepth
extends Node2D
## The machine city far below the acid yard's deck: one out-of-focus picture, mirrored into a sheet
## and moved with the camera by `follow`, so it lies deeper than the ground. View only.

const TILES: int = 2

var rules: AcidRules
var _art: Texture2D
var _size: Vector2 = Vector2.ZERO
var _follow: float = 0.0


func _ready() -> void:
	show_behind_parent = true
	var row: Dictionary = rules.section("depth")
	_art = rules.art(row, "art")
	_size = rules.vec(row, "tile_m") * Ink.PX_PER_M
	_follow = rules.num(row, "follow")
	modulate = rules.colour(row, "tint")


func _process(_delta: float) -> void:
	var eye: Camera2D = get_viewport().get_camera_2d()
	if eye != null:
		position = (get_parent() as Node2D).to_local(eye.global_position) * _follow


func _draw() -> void:
	for x: int in range(-TILES, TILES):
		for y: int in range(-TILES, TILES):
			var flip: Vector2 = Vector2(1 - 2 * posmod(x, 2), 1 - 2 * posmod(y, 2))
			draw_set_transform((Vector2(x, y) + Vector2.ONE * 0.5) * _size, 0.0, flip)
			draw_texture_rect(_art, Rect2(-_size * 0.5, _size), false)
