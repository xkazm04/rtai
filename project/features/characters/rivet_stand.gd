class_name RivetStand
extends RefCounted
## n44 stand (`--stand-n44`): Rivet's bare stand repainted as the robot his walk and run draw
## (tools/art/rivet_stand.py): the base strip with its eight standing cells replaced, in the same
## cells, density and foot line. With it every bare sheet is drawn in one metal and one size
## (RivetLevel). Off, the shipped strip and its colours. Render only.

const FLAG: String = "--stand-n44"
const FILE: String = "stand/" + RivetStrips.BASE
const RUN: String = "p55/" + RivetWalk.RUN
const GRADED: String = "p55/stand/" + RivetWalk.RUN


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The base strip under view art `art`: the repainted one, or the shipped one.
static func base(art: String) -> String:
	var path: String = RivetStrips.DIR + art + "/" + FILE
	if on() and RivetStrips.has_file(path):
		return path
	return RivetStrips.DIR + art + "/" + RivetStrips.BASE


## The file drawn for the strip `path`: the boss pitch's run with its salmon row (up and to the
## right) graded to his metal (tools/art/rivet_grade.py). Everything else stays keyed by `path`.
static func sheet(path: String) -> String:
	if not on():
		return path
	var plate: String = RivetCollar.twin(path)  # n45: the same sheet with his steel collar
	if plate != "":
		return plate
	return RivetStrips.DIR + GRADED if path == RivetStrips.DIR + RUN else path
