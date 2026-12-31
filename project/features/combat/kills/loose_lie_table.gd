class_name LooseLieTable
extends RefCounted
## Where LooseLie's curled man lies in place of the stiff one (--no-boards-n45), measured on the
## sheets: by the stiff sheet, one entry a facing: the column of the curled sheet, 1 = mirrored,
## and the shift in cell px that puts his middle on the stiff man's. Mirrored where the two were
## drawn with their heads at opposite ends (he would turn over as he comes to rest); the upper
## camera's riot officer is drawn bent in his outer facings only and takes those two.
## Constants, because reading a sheet's pixels in play would wait for the graphics card.

const LIES: Dictionary[String, Array] = {
	"p70/cop_patrol_pistol_snap.png":
	[
		Vector4i(0, 0, -3, 13),
		Vector4i(1, 0, -2, -3),
		Vector4i(2, 0, -7, -5),
		Vector4i(3, 1, 259, -14),
		Vector4i(4, 1, 256, -11),
	],
	"p70/cop_riot_pistol_snap.png":
	[
		Vector4i(0, 0, 3, 10),
		Vector4i(0, 0, 138, -26),
		Vector4i(0, 0, 151, -57),
		Vector4i(4, 1, 285, 11),
		Vector4i(4, 1, 287, 6),
	],
	"p70/swat_pistol_snap.png":
	[
		Vector4i(0, 0, -5, -21),
		Vector4i(1, 0, -2, -21),
		Vector4i(2, 0, 20, 4),
		Vector4i(3, 1, 328, -21),
		Vector4i(4, 1, 326, -27),
	],
	"p70/ped_suit_pistol_snap.png":
	[
		Vector4i(0, 0, 9, 26),
		Vector4i(1, 1, 156, 3),
		Vector4i(2, 0, -7, 20),
		Vector4i(3, 0, -10, -1),
		Vector4i(4, 0, -7, -5),
	],
	"p55/cop_patrol_pistol_snap.png":
	[
		Vector4i(0, 0, -2, 26),
		Vector4i(1, 0, 4, 16),
		Vector4i(2, 0, -2, 5),
		Vector4i(3, 1, 267, 1),
		Vector4i(4, 0, -2, -2),
	],
	"p55/cop_riot_pistol_snap.png":
	[
		Vector4i(0, 0, 0, 19),
		Vector4i(1, 0, -7, 14),
		Vector4i(2, 0, 4, 26),
		Vector4i(3, 1, 259, 6),
		Vector4i(4, 1, 256, -6),
	],
	"p55/swat_pistol_snap.png":
	[
		Vector4i(0, 0, 3, 34),
		Vector4i(1, 1, 203, 7),
		Vector4i(2, 0, -4, 7),
		Vector4i(3, 0, -10, 2),
		Vector4i(4, 0, -7, 1),
	],
}


## The entry for a stiff sheet ("res://.../p70/<file>") in facing `col`; x -1 = none.
static func entry(path: String, col: int) -> Vector4i:
	var key: String = path.get_base_dir().get_file().path_join(path.get_file())
	if not LIES.has(key):
		return Vector4i(-1, 0, 0, 0)
	var at: Vector4i = LIES[key][col]
	return at
