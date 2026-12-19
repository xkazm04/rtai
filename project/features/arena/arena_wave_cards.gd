class_name ArenaWaveCards
extends Node2D
## Living wave members outside the full-rig selection use the same armed walk sheets as the rigs.
## The flat view uses the baked top-down cop. Neither representation occupies a full-rig slot.


class Card:
	extends Sprite2D
	var art: String
	var look: int = -1
	var walked: float = 0.0
	var patrol: StreetCopWalk.Contact
	var patrol_strip: String
	var aim_tell: bool = false
	var base_scale: Vector2
	var block_arena: CombatArena
	var block_until: int
	var block_dir: Vector2
	var _step: StreetCopWalk.Contact

	func brace(arena: CombatArena, dir: Vector2) -> void:
		block_arena = arena
		block_until = arena.tick + HumanCardFlinch.BRACE_TICKS
		block_dir = dir

	func pose(feed: RigFeed, i: int) -> void:
		var view: ViewMode = ViewMode.shared()
		var next_art: String = view.art if view.cards and StreetCopWalk.WALKS.has(view.art) else ""
		var gait: String = ""
		var active: bool = feed.has_flag(i, RigFeed.Flag.CONTACT)
		if patrol != null:
			gait = StreetCopWalk.strip_for(StreetCopWalk.gait(feed.vel[i].length(), active))
		var aim: bool = feed.has_flag(i, RigFeed.Flag.AIM_TELL)
		var swap: bool = active != (_step != null) or gait != patrol_strip
		if aim != aim_tell or next_art != art or look != feed.look_of(i) or swap:
			_step = StreetCopWalk.Contact.new() if active else null
			aim_tell = aim
			CopAimGlint.place(self, false)
			patrol_strip = gait
			art = next_art
			look = feed.look_of(i)
			_configure(feed.ids[i])
		if _step != null and not visible:
			_step.reset()
		if visible:
			walked += position.distance_to(feed.pos[i])
		position = feed.pos[i]
		show()
		if centered:
			rotation = feed.face[i] + PI * 0.5
			return
		if block_arena != null:
			if block_arena.tick < block_until:
				_draw_block(feed.ids[i])
				return
			block_arena = null
			_configure(feed.ids[i])
		var facing: Vector2i = RigHeadCard.frame_of(feed.face[i])
		var phase: float = walked / (StreetQuestCards.STRIDE_M * SimConst.PX_PER_M)
		var moving: bool = feed.vel[i].length() > StreetWalkerCards.MOVING
		var stride: int = StreetWalkerCards.stride_frame(phase, moving)
		if moving and texture.resource_path.get_file() == CastRiotAnchors.EIGHT:
			stride *= 2  # The original four poses are the even rows of the registered strip.
		frame_coords = Vector2i(facing.x, stride)
		_place(feed, i, facing, moving)
		flip_h = facing.y != 0
		CopAimGlint.place(self, aim_tell, moving)

	func _place(feed: RigFeed, i: int, facing: Vector2i, moving: bool) -> void:
		if _step != null and _step.registered != null:
			feed.contacts(i).follow(_step, feed.ids[i], aim_tell and not moving)
			var hint: Vector2 = feed.vel[i] / SimClock.TICK_RATE
			transform = FoeFootprint.place(_step, feed.pos[i], facing, base_scale, hint)
			frame_coords.y = _step.cell
			FoeFootprint.publish(self, _step.support)
		elif patrol != null and texture.resource_path.get_file() == patrol_strip:
			if moving:
				transform = patrol.place(feed.pos[i], facing, base_scale, SimConst.PX_PER_M)
				frame_coords.y = posmod(patrol.cell, vframes)
			else:
				patrol.reset()
				skew = 0.0
				scale = base_scale

	func _draw_block(id: int) -> void:
		if _step != null:
			FoeFootprint.publish(self)
			_step.reset()
			skew = 0.0
		CopAimGlint.place(self, false)
		var path: String = StreetWalkerCards.DIR + HumanCardFlinch.brace_path(art)
		texture = StreetStrips.get_tex(path)
		vframes = 1
		var cell: Vector2 = texture.get_size() / Vector2(hframes, 1)
		offset = -cell * Vector2(0.5, StreetCopWalk.FOOT_Y)
		var height: float = StreetWalkerCards.HEIGHT_BY_ART.get(art, StreetWalkerCards.HEIGHT_M)
		var k: float = StreetCrowdCards.body_scale(id, StreetCrowdCards.COP_SCALE_VAR)
		scale = (
			Vector2.ONE * (height * SimConst.PX_PER_M * k * StreetCopWalk.fill_of(path) / cell.y)
		)
		StreetWalkerHit.face(self, block_dir)

	func _configure(id: int) -> void:
		FoeFootprint.publish(self)
		rotation = 0.0
		skew = 0.0
		flip_h = false
		var row: String = "cop/" + RigVariant.crowd(look).head
		var sheets: Dictionary = StreetCopWalk.WALKS.get(art, {})
		centered = not sheets.has(row)
		if centered:
			if not art.is_empty():
				Log.warn("arena", "no armed walk for %s/%s, using the flat cop" % [art, row])
			hframes = 1
			vframes = 1
			texture = QuestArt.shared().texture(&"cop")
			offset = Vector2.ZERO
			scale = QuestArt.shared().size_m(&"cop") * SimConst.PX_PER_M / texture.get_size()
			return
		var file: String = sheets[row]
		if (aim_tell or _step != null) and file == CastSwatAnchors.FOUR:
			file = CastSwatAnchors.EIGHT
		if (HumanCardFlinch.enabled() or _step != null) and file == CastRiotAnchors.FOUR:
			file = CastRiotAnchors.WALK
		if patrol != null and file == StreetCopWalk.ORIGINAL:
			file = patrol_strip
			patrol.configure(art.path_join(file))
		var path: String = StreetWalkerCards.DIR + art + "/" + file
		if _step != null:
			_step.configure(path)
		texture = StreetStrips.get_tex(path)
		hframes = RigHeadCard.FRAMES
		vframes = StreetCopWalk.rows_of(file)
		var cell: Vector2 = texture.get_size() / Vector2(hframes, vframes)
		var foot_y: float = (
			StreetCopWalk.FOOT_Y
			if file == patrol_strip or CastCards.anchored(path)
			else StreetWalkerCards.FOOT_Y
		)
		offset = -cell * Vector2(0.5, foot_y)
		var h: float = StreetWalkerCards.HEIGHT_BY_ART.get(art, StreetWalkerCards.HEIGHT_M)
		var k: float = StreetCrowdCards.body_scale(id, StreetCrowdCards.COP_SCALE_VAR)
		scale = Vector2.ONE * (h * SimConst.PX_PER_M * k * StreetCopWalk.fill_of(path) / cell.y)
		base_scale = scale


var _standing: Array[Fighter]
var _rigs: CharacterRigs
var _cards: Dictionary[int, Card] = {}


static func attach(rigs: CharacterRigs, standing: Array[Fighter]) -> ArenaWaveCards:
	var layer: ArenaWaveCards = ArenaWaveCards.new()
	layer._rigs = rigs
	layer._standing = standing
	layer.process_priority = rigs.process_priority + 1
	layer.y_sort_enabled = true
	rigs.add_child(layer)
	return layer


func card_for(id: int) -> Sprite2D:
	return _cards.get(id)


func _process(_delta: float) -> void:
	var keep: Dictionary[int, bool] = {}
	for h: Fighter in _standing:
		if not h.alive() or FoeCastView.covers(_rigs, h):
			continue
		var card: Card = _cards.get(h.id)
		var i: int = _rigs.feed.ids.find(h.id)
		if i >= 0 and i < _rigs.feed.count and not _rigs.full_row(i):
			if card == null:
				card = Card.new()
				if h.archetype == &"patrol_cop":
					card.patrol = StreetCopWalk.Contact.new()
				card.hide()
				add_child(card)
				_cards[h.id] = card
			if not card.visible and card.patrol != null:
				card.patrol.reset()
			card.pose(_rigs.feed, i)
		elif card != null:
			card.hide()
		keep[h.id] = true
	for id: int in _cards.keys():
		if not keep.has(id):
			_cards[id].hide()
			_cards[id].queue_free()
			@warning_ignore("return_value_discarded")
			_cards.erase(id)
