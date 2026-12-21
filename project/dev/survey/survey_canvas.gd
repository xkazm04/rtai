class_name SurveyCanvas
extends RefCounted
## One surveyed area's stitched image (dev/survey): each tile's kept square blitted where the job's
## grid puts it, then saved as a lossless PNG and a smaller lossy webp (the delivered copy), its
## quality stepped down until the file fits `max_bytes`.

const QUALITY_STEP: float = 0.08
const QUALITY_FLOOR: float = 0.5

var size: Vector2i
var tiles: int = 0
var _image: Image = null


func _init(p_size: Vector2i) -> void:
	size = p_size


## Blits `crop` (x, y, w, h in the frame) of `frame` at `at` (px in the area image).
func put(frame: Image, crop: Rect2i, at: Vector2i) -> bool:
	if frame == null or not Rect2i(Vector2i.ZERO, frame.get_size()).encloses(crop):
		return false
	if _image == null:
		_image = Image.create_empty(size.x, size.y, false, frame.get_format())
	elif frame.get_format() != _image.get_format():
		frame.convert(_image.get_format())
	_image.blit_rect(frame, crop, at)
	tiles += 1
	return true


func save(png: String, webp: String, webp_size: Vector2i, quality: float, max_bytes: int) -> bool:
	if _image == null:
		return false
	for path: String in [png, webp]:
		if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
			return false
	if _image.save_png(png) != OK:
		return false
	var small: Image = _image.duplicate() as Image
	if webp_size != size:
		small.resize(webp_size.x, webp_size.y, Image.INTERPOLATE_LANCZOS)
	var q: float = quality
	while q >= QUALITY_FLOOR:
		if small.save_webp(webp, true, q) != OK:
			return false
		if max_bytes <= 0 or FileAccess.get_file_as_bytes(webp).size() <= max_bytes:
			return true
		q -= QUALITY_STEP
	return false
