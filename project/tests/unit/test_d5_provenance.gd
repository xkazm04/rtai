extends GutTest
## d5-close: every D5 art PNG is AI-assisted, so each one needs a line in the Steam AI-provenance
## logs (steam/ai-provenance, outside res://) before it can ship or be store-marked.

const ART_ROOT: String = "res://features"


func _d5_pngs(dir: String, out: Array[String]) -> void:
	for sub: String in DirAccess.get_directories_at(dir):
		_d5_pngs(dir.path_join(sub), out)
	if not dir.contains("/art/d5"):
		return
	for file: String in DirAccess.get_files_at(dir):
		if file.get_extension() == "png":
			out.append(dir.path_join(file).replace("res://", "project/"))


func test_every_d5_png_has_a_provenance_line() -> void:
	var pngs: Array[String] = []
	_d5_pngs(ART_ROOT, pngs)
	assert_gt(pngs.size(), 0, "found the D5 art")
	var logged: Dictionary[String, bool] = ArtProvenance.logged_files()
	var missing: Array[String] = []
	for png: String in pngs:
		if not logged.has(png):
			missing.append(png)
	assert_eq(missing, [] as Array[String], "D5 PNGs without a provenance line")
