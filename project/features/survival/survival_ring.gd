class_name SurvivalRing
extends RefCounted
## Each roster gets its own rotation. Delayed spawns keep their original angular slots.

var bounds: Rect2
var radius: float
var rng: RandomNumberGenerator


func _init(registry: RngRegistry, inside: Rect2, ring_m: float) -> void:
	rng = registry.stream(&"survival_ring")
	bounds = inside
	radius = ring_m


func for_roster(count: int) -> Callable:
	return point.bind(count, rng.randf_range(0.0, TAU))


func point(index: int, count: int, start: float) -> Vector2:
	var offset: Vector2 = Vector2.from_angle(start + TAU * index / count) * radius
	return (bounds.get_center() + offset).clamp(bounds.position, bounds.end)
