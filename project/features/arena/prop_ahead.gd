class_name PropAhead
extends RefCounted
## n45 first-hitch: the standing props at every pitch this view shows, and the outlines the plan's
## tall ones cut a hidden body by (PropCardPolys), made behind the load. Each cost its frame before:
## the boss pitch's cards 22-34 ms at the swap (tick 32), an outline 13-21 ms the first time a body
## went behind a crate row or a dumpster. The strips decode side by side on the loader's threads.


static func warm(arena: ArenaStage) -> void:
	if arena == null:
		return
	var t0: int = Time.get_ticks_usec()
	var arts: PackedStringArray = WarmArts.arts()
	var asked: PackedStringArray = ask(arts)
	for s: ArenaStation in arena.stations.stations:
		for p: ArenaStation.Prop in s.props:
			if ArenaFloorView.PROP_H_M.get(p.kind, 0.0) >= PropOcclusion.MIN_H_M:
				for art: String in arts:
					trace(p.kind, p.size, art)
	for path: String in asked:  # gives the loader its request back; the cards hold the strips
		@warning_ignore("return_value_discarded")
		ResourceLoader.load_threaded_get(path)
	Log.info("arena", "props ahead: %d us" % (Time.get_ticks_usec() - t0))


## Asks the loader's threads for the strips of `arts` not loaded yet; PropCards.make() then finds
## or awaits them. A strip an art lacks is left to make()'s own fallback.
static func ask(arts: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if not TextureThreads.allowed():
		return out
	var props: Dictionary = PropCards.table().get("props", {})
	for art: String in arts:
		for row: Dictionary in props.values():
			for key: String in ["art", "print_art"]:
				var path: String = str(row.get(key, "")).replace("<art>", art)
				if out.has(path) or not ResourceLoader.exists(path, "Texture2D"):
					continue
				if ResourceLoader.has_cached(path):
					continue
				if ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
					@warning_ignore("return_value_discarded")
					out.append(path)
	return out


## The outline of cover `kind`, `size` metres on the ground, under `art`: kept once traced.
static func trace(kind: String, size: Vector2, art: String) -> void:
	var name: String = PropCards.ARENA_KIND.get(kind, "")
	var unit: Rect2 = Rect2(Vector2.ZERO, Vector2.ONE)
	@warning_ignore("return_value_discarded")
	PropCardPolys.of(PropCards.of_art(art), name, Rect2(Vector2.ZERO, size), unit)
