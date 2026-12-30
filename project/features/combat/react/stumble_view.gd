class_name StumbleView
extends Node
## n45 (--stumble-n45), render only: finds the men who are shouldered aside (SolidBodies.shoved) or
## met by a thrown body (StanceTally.knocked) and draws StreetStumble over the card they already
## have. A tell, a shot, a blow, a wound, a fall or a finisher takes the drawing back at once.

const FLAG: String = "--stumble-n45"
const KINDS: Array[StringName] = [&"patrol_cop"]
const SHEET: String = "p70/cop_patrol_stumble.png"
## Shoved less than this (m) within GAP ticks he only sways: no stumble.
const LEAST_M: float = 0.1
const GAP: int = 8


## What a shove has come to, and the card it is drawn on.
class Man:
	var seen: Vector2 = Vector2.ZERO
	var way: Vector2 = Vector2.ZERO
	var last: int = -1000
	var step: StreetStumble
	var loan: StreetCardLoan = StreetCardLoan.new()


## Before the rigs and the acting pass touch their cards again.
class Restore:
	extends Node
	var pass_now: StumbleView

	func _process(_delta: float) -> void:
		pass_now.restore()


var host: ArenaRigs
var arena: CombatArena
## Stumbles drawn, and shoves that a tell or a wound kept from being drawn (labs and tests).
var drawn: int = 0
var barred: int = 0
var _men: Dictionary[int, Man] = {}


static func attach(drawer: RigHost, stage: CombatArena) -> void:
	if not LaunchArgs.on(FLAG) or not drawer is ArenaRigs:
		return
	var view: StumbleView = StumbleView.new()
	view.name = "StumbleView"
	view.host = drawer as ArenaRigs
	view.arena = stage
	view.process_priority = drawer.rigs.process_priority + 5
	var back: Restore = Restore.new()
	back.pass_now = view
	back.process_priority = RigTickOrder.RIG_PRIORITY - 1
	view.add_child(back)
	drawer.add_child(view)
	StreetStrips.prefetch(StreetWalkerCards.DIR + SHEET)
	if stage.duel != null and stage.duel.stance != null:
		@warning_ignore("return_value_discarded")
		stage.duel.stance.tally.knocked.connect(view.knock)


## A thrown body met him.
func knock(h: Fighter, line: Vector2) -> void:
	if not KINDS.has(h.archetype):
		return
	var m: Man = _man(h.id)
	m.step = StreetStumble.start(line, h.facing, arena.tick)
	m.last = arena.tick


func stumbling(id: int) -> StreetStumble:
	return _men[id].step if _men.has(id) else null


func restore() -> void:
	for id: int in _men:
		_men[id].loan.give_back()


func _process(_delta: float) -> void:
	for h: Fighter in arena.hostiles:
		if not KINDS.has(h.archetype):
			continue
		_watch(h)
		if _men.has(h.id) and _men[h.id].step != null:
			_draw(h, _men[h.id])


func _man(id: int) -> Man:
	if not _men.has(id):
		_men[id] = Man.new()
	return _men[id]


func _watch(h: Fighter) -> void:
	if arena.solid == null or not arena.solid.shoved.has(h.id):
		return
	var m: Man = _man(h.id)
	var by: Vector2 = arena.solid.shoved[h.id] - m.seen
	m.seen = arena.solid.shoved[h.id]
	if by == Vector2.ZERO:
		return
	m.way = by if arena.tick - m.last > GAP else m.way + by
	m.last = arena.tick
	if m.step != null:
		m.step.push(arena.tick)
	elif m.way.length() >= LEAST_M:
		if _busy(h, arena.tick):
			barred += 1
			return
		m.step = StreetStumble.start(m.way, h.facing, arena.tick)
		drawn += 1


## Whatever he does or suffers himself is worth more than the stumble.
func _busy(h: Fighter, since: int) -> bool:
	if not h.alive() or host.hidden.has(h.id) or host.gone.has(h.id):
		return true
	if h.hurt_tick >= since or h.swing_left > 0 or h.tell_left > 0:
		return true
	if RangedTell.left(h, arena) > 0:
		return true
	var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
	if mind != null and mind.agent.shot_tick >= since:
		return true
	var fx: FighterFx = arena.areas.effect(h) if arena.areas != null else null
	return fx != null and (fx.down_ticks > 0 or fx.burn_ticks > 0)


func _draw(h: Fighter, m: Man) -> void:
	var step: StreetStumble = m.step
	var card: Sprite2D = _card(h)
	if card == null or _busy(h, arena.tick - step.age(arena.tick)):
		m.step = null
		return
	step.looks = h.facing
	var base: Transform2D = StreetCardLoan.placed_of(card)
	var size: Vector2 = Vector2(base.x.length(), absf(base.y.y))
	var xf: Transform2D = step.place(h.pos * SimConst.PX_PER_M, size, arena.tick)
	if step.over:
		m.step = null
		return
	m.loan.take(card)
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + SHEET)
	card.hframes = RigHeadCard.FRAMES
	card.vframes = StreetStumble.HOLD.size()
	card.frame_coords = Vector2i(step.face.x, step.beat)
	card.flip_h = step.face.y == 1
	card.offset = -StreetStumbleMarks.ROOT
	m.loan.place(xf)


## His whole-figure card, on whichever of the two hosts draws him now; null while neither does.
func _card(h: Fighter) -> Sprite2D:
	var rig: CutRig = host.rigs.rig_for(h.id)
	var card: Sprite2D = null
	if rig == null:
		card = host.wave_cards.card_for(h.id) if host.wave_cards != null else null
	elif StreetWalkerCards.hides_parts(rig) and not StreetWalkerFall.down(rig):
		card = rig.head_card
	if card == null or card.texture == null or card.centered or not card.is_visible_in_tree():
		return null
	if card.has_meta(SquadCarPose.CELL):
		var cover: Sprite2D = card.get_meta(SquadCarPose.CELL)
		if cover.is_visible_in_tree():
			return null
	return card if card.vframes in [4, 8] else null  # not a hit, a fall or a flat cop
