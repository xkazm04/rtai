class_name RivetStand
extends RefCounted
## n44 stand (`--stand-n44`): Rivet's bare stand repainted as the robot his walk and run draw
## (tools/art/rivet_stand.py): the base strip with its eight standing cells replaced, in the same
## cells, density and foot line. With it every bare sheet is drawn in one metal and one size
## (RivetLevel). Off, the shipped strip and its colours. Render only.

const FLAG: String = "--stand-n44"
const FILE: String = "stand/" + RivetStrips.BASE


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The base strip under view art `art`: the repainted one, or the shipped one.
static func base(art: String) -> String:
	var path: String = RivetStrips.DIR + art + "/" + FILE
	if on() and RivetStrips.has_file(path):
		return path
	return RivetStrips.DIR + art + "/" + RivetStrips.BASE
