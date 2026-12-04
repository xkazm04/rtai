class_name StanceSlump
extends Node
## Weekend lab --stance: a broken body hangs. Its standing card leans over about its feet
## and sways until the break ends. Runs after the rigs posed the card this frame. Render only.

const LEAN: float = 0.38
const SWAY: float = 0.05
const PRIORITY: int = 100

var arena: CombatArena
var figures: FigureTop
var _leaning: Dictionary[Sprite2D, bool] = {}


static func over(host: CombatOverlays) -> StanceSlump:
	var s: StanceSlump = StanceSlump.new()
	s.arena = host.arena
	s.figures = host.figures
	s.process_priority = PRIORITY
	return s


func _process(_delta: float) -> void:
	for card: Sprite2D in _leaning.keys():
		if is_instance_valid(card):
			card.rotation = 0.0
	_leaning.clear()
	for h: Fighter in arena.hostiles:
		if not h.alive() or not arena.duel.stance.broken(h.id):
			continue
		var card: Sprite2D = figures.card_of(h)
		if card == null or not card.is_visible_in_tree():
			continue
		var side: float = 1.0 if h.id % 2 == 0 else -1.0
		card.rotation = side * LEAN + sin(arena.tick * 0.16 + h.id) * SWAY
		_leaning[card] = true
