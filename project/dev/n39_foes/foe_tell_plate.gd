class_name FoeTellPlate
extends TellStillPlate
## TellStillPlate reads a kind's cell off the cast's view sheets; a new kind draws its own card
## (NewFoeCard), so its cell is read there: <card file>#<facing column>,<pose row>.


func _cell_of(scene: Node, foe: Fighter) -> String:
	var at: Vector2 = foe.pos * SimConst.PX_PER_M
	for n: Node in scene.find_children("*", "Sprite2D", true, false):
		var card: NewFoeCard = n as NewFoeCard
		if card == null or not card.is_visible_in_tree() or card.kind != foe.archetype:
			continue
		if card.global_position.distance_to(at) < 2.0 * SimConst.PX_PER_M:
			var file: String = card.texture.resource_path.get_file()
			return "%s#%d,%d" % [file, card.frame_coords.x, card.frame_coords.y]
	return super._cell_of(scene, foe)
