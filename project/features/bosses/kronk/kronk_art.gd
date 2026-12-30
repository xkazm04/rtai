class_name KronkArt
extends RefCounted
## Kronk's painted parts (features/bosses/kronk/art/<name>.png), each optional: a part that is
## not there is drawn as the first-pass shape it replaces. Loaded once.

const DIR: String = "res://features/bosses/kronk/art/"

static var _cache: Dictionary[StringName, Texture2D] = {}


## The part `name`, or null when its file is not in the build.
static func tex(name: StringName) -> Texture2D:
	if not _cache.has(name):
		var path: String = "%s%s.png" % [DIR, name]
		_cache[name] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _cache[name]


## Draws `t` centred on `at`, `w` px wide (its own aspect); `turn.x` radians, `turn.y` alpha; `dark`
## 0..1.
static func stamp(
	ci: CanvasItem, t: Texture2D, at: Vector2, w: float, turn: Vector2, dark: float = 0.0
) -> void:
	var size: Vector2 = Vector2(w, w * t.get_size().y / t.get_size().x)
	ci.draw_set_transform(at, turn.x, Vector2.ONE)
	ci.draw_texture_rect(
		t, Rect2(-size * 0.5, size), false, Color(1.0 - dark, 1.0 - dark, 1.0 - dark, turn.y)
	)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
