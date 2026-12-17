class_name DuelCatalog3D
extends RefCounted
## Only checked-in adapters can be selected. JSON names adapters by stable ID.
const RIGS: Dictionary[StringName, GDScript] = {
	&"servo": preload("res://dev/servo3d/delivery_hub.gd"),
	&"kiln": preload("res://dev/boss3d/examples/kiln.gd"),
}
const STYLES: Dictionary[StringName, GDScript] = {
	&"carbon": preload("res://dev/servo3d/carbon/style.gd"),
	&"night": preload("res://dev/servo3d/night/style.gd"),
	&"express": preload("res://dev/servo3d/express/style.gd"),
	&"edition": preload("res://dev/servo3d/edition/style.gd"),
}
const TITLES: Dictionary[StringName, StringName] = {
	&"carbon": &"DELIVERY__CARBON",
	&"night": &"DELIVERY__NIGHT",
	&"express": &"DELIVERY__BLUE",
	&"edition": &"DELIVERY__EDITION",
}
const NUMBERS: Dictionary[StringName, String] = {
	&"carbon": "01", &"night": "02", &"express": "09", &"edition": "10"
}

static var selected_boss: StringName = &"servo"
static var selected_art: StringName
static var selected_weapon: StringName = &"fists"


static func rig_for(id: StringName) -> DuelRig3D:
	var instance: Variant = RIGS[id].new()
	if instance is DuelRig3D:
		return instance
	return null


static func style_for(id: StringName) -> DuelStyle3D:
	var instance: Variant = STYLES[id].new()
	if instance is DuelStyle3D:
		return instance
	return null
