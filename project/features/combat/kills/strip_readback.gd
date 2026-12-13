class_name StripReadback
extends RefCounted
## PF-06b (n39 round 4): the second stutter of a fight's first deaths was not a shader compile. A
## dropped gun is laid beside the settled body (GroundDropShowcase), and the body's outline is
## measured from its kill strip's pixels, read back from the GPU in the draw: 25 ms for a
## 3690 x 2410 strip (cop_patrol_smg_stitch, windowed, seed 1), again for every other cell of the
## same strip (tick 466 and again at tick 574). With `--warm-kills` on (the default) the last
## strip read back is kept, so the next death on it reads no pixels. One image at most (a kill
## strip is up to ~35 MB in memory), replaced by the next strip. Pixels and placement are the
## same; only how often the GPU is read moves. `--warm-kills=off` = every outline reads it back.

static var _rid: RID = RID()
static var _image: Image = null


## `tex`'s pixels, decompressed: the kept copy when `tex` was the last one read.
static func image(tex: Texture2D) -> Image:
	if _image != null and _rid == tex.get_rid():
		return _image
	var got: Image = tex.get_image()
	if got.is_compressed():
		@warning_ignore("return_value_discarded")
		got.decompress()
	if FightWarm.enabled():
		_rid = tex.get_rid()
		_image = got
	return got


## Drops the kept copy (tests; a view change that frees the strip frees its RID anyway).
static func clear() -> void:
	_rid = RID()
	_image = null


static func kept() -> bool:
	return _image != null
