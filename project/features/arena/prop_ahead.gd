class_name PropAhead
extends Node
## n45 first-hitch: the standing props at every pitch this view shows, and the outlines the plan's
## tall ones cut a hidden body by (PropCardPolys), made before they are needed. Each cost its frame:
## the boss pitch's cards 22-34 ms at the swap (tick 32), an outline 13-21 ms the first time a body
## went behind a crate row or a dumpster, a boss arena's dressing 8-9 ms at tick 33.
## Behind the load: every strip is asked of the loader's threads and the outlines are traced (they
## need the picture back from the graphics card, which waits for it in the middle of a fight).
## Then, before the art turns to the boss pitch: the strips are collected, a little a frame, and
## that pitch's set is put together from them.

const KEYS: PackedStringArray = ["art", "print_art"]

## Collecting may take this much of a frame: all 80 strips must be in before the turn at tick 32.
const COLLECT_US: int = 1500

var floor_view: ArenaFloorView = null
var _asked: PackedStringArray = PackedStringArray()
## Collected strips, held until the sets are made (a dressing's: until its own load finds them).
var _held: Array[Resource] = []
var _frames: int = 0


static func attach(host: Node, floor_now: ArenaFloorView) -> void:
	var ahead: PropAhead = PropAhead.new()
	ahead.floor_view = floor_now
	host.add_child(ahead)


func _ready() -> void:
	var arena: ArenaStage = floor_view.stage as ArenaStage
	if arena == null:
		queue_free()
		return
	var t0: int = Time.get_ticks_usec()
	var arts: PackedStringArray = WarmArts.arts()
	var high: Array[ArenaStation.Prop] = tall(arena)
	for art: String in arts:
		_ask_props(art, high)  # first in the threads' queue: the load waits for these
	for art: String in arts:
		trace(high, art)
	for art: String in arts:
		_ask_props(art)
	_ask_dressing(floor_view.get_parent(), WarmArts.boss_art())
	Log.info("arena", "props ahead: %d us" % (Time.get_ticks_usec() - t0))


func _process(_delta: float) -> void:
	_frames += 1
	var until: int = Time.get_ticks_usec() + COLLECT_US
	for i: int in range(_asked.size() - 1, -1, -1):
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(
			_asked[i]
		)
		if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_held.append(ResourceLoader.load_threaded_get(_asked[i]))
			_asked.remove_at(i)
		if Time.get_ticks_usec() > until:
			return
	if not _asked.is_empty():
		return
	for art: String in WarmArts.arts():
		@warning_ignore("return_value_discarded")
		PropCards.of_art(art)
	Log.info("arena", "props ahead: both pitches ready at frame %d" % _frames)
	set_process(false)  # stays in the tree: it holds the dressing's strips


## The plan's props a body can hide behind.
static func tall(arena: ArenaStage) -> Array[ArenaStation.Prop]:
	var out: Array[ArenaStation.Prop] = []
	for s: ArenaStation in arena.stations.stations:
		for p: ArenaStation.Prop in s.props:
			if ArenaFloorView.PROP_H_M.get(p.kind, 0.0) >= PropOcclusion.MIN_H_M:
				out.append(p)
	return out


## Their outlines under `art`, kept once traced: from cards of these kinds alone, so the load waits
## for two strips and not for the city's fifty (the same textures, so the same outlines).
static func trace(props: Array[ArenaStation.Prop], art: String) -> void:
	var rows: Dictionary = {}
	var all: Dictionary = PropCards.table().get("props", {})
	for p: ArenaStation.Prop in props:
		var card: String = PropCards.ARENA_KIND.get(p.kind, "")
		if all.has(card):
			rows[card] = all[card]
	var fallback: Dictionary = PropCards.table().get("art_fallback", {})
	var names: Array[String] = Array(rows.keys(), TYPE_STRING, &"", null)
	var cards: PropCards = PropCards.make(rows, names, art, fallback)
	for p: ArenaStation.Prop in props:
		var card: String = PropCards.ARENA_KIND.get(p.kind, "")
		var ground: Rect2 = Rect2(Vector2.ZERO, p.size)
		@warning_ignore("return_value_discarded")
		PropCardPolys.of(cards, card, ground, Rect2(Vector2.ZERO, Vector2.ONE))


## The strips of `only` these props (empty: of every one) under `art`.
func _ask_props(art: String, only: Array[ArenaStation.Prop] = []) -> void:
	var props: Dictionary = PropCards.table().get("props", {})
	var cards: Array = props.keys()
	if not only.is_empty():
		cards = only.map(
			func(p: ArenaStation.Prop) -> String: return PropCards.ARENA_KIND.get(p.kind, "")
		)
	for card: String in cards:
		var row: Dictionary = props.get(card, {})
		for key: String in KEYS:
			_ask(str(row.get(key, "")).replace("<art>", art))


## The pieces of the boss arena's dressing under `world`, at the boss pitch.
func _ask_dressing(world: Node, boss: String) -> void:
	for node: Node in world.get_children() if world != null and boss != "" else []:
		if node is BossDressing:
			var dressing: BossDressing = node
			for piece: String in dressing.ids:
				_ask(dressing._path.replace("<piece>", piece).replace("<art>", boss))


## A strip an art lacks is left to the cards' own fallback.
func _ask(path: String) -> void:
	if not TextureThreads.allowed() or _asked.has(path) or ResourceLoader.has_cached(path):
		return
	if not ResourceLoader.exists(path, "Texture2D"):
		return
	if ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
		@warning_ignore("return_value_discarded")
		_asked.append(path)
