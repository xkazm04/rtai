class_name PropOutlines
extends RefCounted
## n45 first-hitch: the outlines a hidden body is cut by (PropCardPolys), traced on a worker thread.
## A trace on first use asks the graphics card for the strip's picture back and waits for it, 13-21
## ms in the middle of a fight. The same picture lies in the strip's imported file, so it is read
## there: `run` may be called off the main thread, `keep` hands the shapes over on it.


class Job:
	extends RefCounted
	var path: String = ""  # with <art> in it, as the table has it
	var art: String = ""
	var cell: int = 0
	var strip: Texture2D = null
	var shape: Array[PackedVector2Array] = []


## A CompressedTexture2D file up to its picture, for one stored as raw blocks (engine 4.7,
## CompressedTexture2D::load_image_from_file); any other kind is left to the first use.
const HEAD: int = 52
const MAGIC: String = "GST2"

var jobs: Array[Job] = []


## One job a (strip, cell) that `props` show under `arts`, in the order they are laid out.
static func of(props: Array[ArenaStation.Prop], arts: PackedStringArray) -> PropOutlines:
	var out: PropOutlines = PropOutlines.new()
	var seen: Dictionary[String, bool] = {}
	var rows: Dictionary = PropCards.table().get("props", {})
	for art: String in arts:
		for p: ArenaStation.Prop in props:
			var row: Dictionary = rows.get(PropCards.ARENA_KIND.get(p.kind, ""), {})
			var job: Job = Job.new()
			job.path = row.get("art", "")
			job.art = art
			job.cell = _cell(row, p.size)
			var key: String = "%s:%s:%d" % [job.path, art, job.cell]
			if not seen.has(key) and not job.path.is_empty():
				seen[key] = true
				out.jobs.append(job)
	return out


func run() -> void:
	var fallback: Dictionary = PropCards.table().get("art_fallback", {})
	for job: Job in jobs:
		job.strip = PropCards.art_texture(job.path, job.art, fallback)
		job.shape = PropCardPolys.traced(picture(job.strip), job.cell)


## Main thread, after `run`: a shape that could not be read is traced on its first use, as before.
func keep() -> int:
	var kept: int = 0
	for job: Job in jobs:
		if not job.shape.is_empty():
			PropCardPolys._unit_cache[PropCardPolys.key_of(job.strip, job.cell)] = job.shape
			kept += 1
	return kept


## The picture in `strip`'s imported file; null when it is not stored as raw blocks.
static func picture(strip: Texture2D) -> Image:
	var tex: CompressedTexture2D = strip as CompressedTexture2D
	var file: FileAccess = null if tex == null else FileAccess.open(tex.load_path, FileAccess.READ)
	if file == null or file.get_length() <= HEAD:
		return null
	var head: PackedByteArray = file.get_buffer(HEAD)
	if head.slice(0, 4).get_string_from_ascii() != MAGIC or head.decode_u32(36) != 0:
		return null
	var wide: int = head.decode_u16(40)
	var high: int = head.decode_u16(42)
	var mips: bool = head.decode_u32(44) > 0
	var format: int = head.decode_u32(48)
	if format >= Image.FORMAT_MAX:
		return null
	var blocks: PackedByteArray = file.get_buffer(file.get_length() - HEAD)
	return Image.create_from_data(wide, high, mips, format as Image.Format, blocks)


## The strip cell a prop of ground `size` shows (PropCards.facing, as PropCardPolys.of asks it).
static func _cell(row: Dictionary, size: Vector2) -> int:
	var cards: PropCards = PropCards.new()
	var turns: float = row.get("turn", 0.0)
	cards._turn[0] = turns * PI * 0.5
	return cards.facing(0, 0.0 if size.x >= size.y else PI * 0.5).x
