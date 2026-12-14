class_name ShaderWarm
extends CanvasLayer
## n40 impact: the hit and death shaders drawn once, nearly invisible, for FRAMES frames at a
## fight's attach, so the GPU builds their pipelines behind the load instead of on the frame of the
## first robot hit or the first death (a lone 26-29 ms "pipeline" frame at the prologue's first kill
## was what was left once the strips and sounds loaded on a worker). One 4 px square per shader in
## the top-left corner at 1 % alpha, under everything; freed after FRAMES. On by default since
## d40 (ImpactN40.warm).

const SHADERS: PackedStringArray = [
	"res://features/combat/react/plate_recoil.gdshader",
	"res://features/combat/kills/kill_char.gdshader",
	"res://features/combat/kills/robot_overload.gdshader",
	"res://features/combat/hit_feel/ink_line.gdshader",
]
const FRAMES: int = 3
const SIZE: int = 4
const ALPHA: float = 0.01

var _left: int = FRAMES


## Adds the warm under `parent` (a node in the tree); null with the pass off, or headless (nothing
## draws there, and the dummy renderer's shader compiler complains about these shaders).
static func attach(parent: Node) -> ShaderWarm:
	if not ImpactN40.warm() or parent == null or DisplayServer.get_name() == "headless":
		return null
	return build(parent, SHADERS)


## The warm with `shaders` (tests pass none), added under `parent`.
static func build(parent: Node, shaders: PackedStringArray) -> ShaderWarm:
	var w: ShaderWarm = ShaderWarm.new()
	w.name = "ShaderWarm"
	w.layer = -100
	var img: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	for path: String in shaders:
		w.add_child(_square(tex, path))
	var clip: Sprite2D = _square(tex, "")  # the masked deaths' clip_children pass
	clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	clip.add_child(_square(tex, ""))
	w.add_child(clip)
	parent.add_child(w)
	return w


static func _square(tex: Texture2D, shader_path: String) -> Sprite2D:
	var s: Sprite2D = Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = Vector2.ONE
	s.self_modulate = Color(1.0, 1.0, 1.0, ALPHA)
	if not shader_path.is_empty() and ResourceLoader.exists(shader_path):
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = load(shader_path) as Shader
		s.material = m
	return s


func _process(_delta: float) -> void:
	_left -= 1
	if _left <= 0:
		queue_free()
