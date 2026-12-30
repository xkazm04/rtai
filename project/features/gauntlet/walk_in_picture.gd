class_name WalkInPicture
extends Node
## Tells a run how much ground its window shows (SquadWalkIn), as a recorded choice between ticks.
## A 16:9 window or narrower says nothing: that picture is the run's own default. A film
## (--pick-view) shows a metre for every 32 pixels, so one past 1440 across says so too: another
## fight than a count's.

var waves: GauntletWaves
var px_per_m: float = 32.0


## null with --walk-in-n45 off.
static func attach(host: Node, p_waves: GauntletWaves, ppm: float) -> WalkInPicture:
	if p_waves.walk_in == null:
		return null
	var out: WalkInPicture = WalkInPicture.new()
	out.waves = p_waves
	out.px_per_m = ppm
	host.add_child(out)
	return out


func _process(_delta: float) -> void:
	tell(half_m(get_viewport().get_visible_rect().size, px_per_m, ViewMode.shared().ground_k()))


func tell(half: Vector2) -> void:
	var value: int = SquadWalkIn.packed(half)
	if value != SquadWalkIn.packed(waves.walk_in.picture):
		if waves.choices.take(SquadWalkIn.CHOICE, value):
			var m: Vector2 = waves.walk_in.picture
			Log.info("walk_in", "picture %.1f x %.1f m: not the fight of a count" % [m.x, m.y])


static func half_m(size_px: Vector2, ppm: float, ground_k: float) -> Vector2:
	return Vector2(size_px.x, size_px.y / ground_k) * 0.5 / ppm
