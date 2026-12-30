class_name CopGunLow
extends Node
## n45 (--cop-low-n45), render only: a patrol cop who walks, runs or waits holds his pistol at his
## leg and brings it up on the first tick of a wind-up, so a raised arm always means a shot. The
## low sheets are the shipped ones cell for cell with other arms: only the texture is lent, after
## every other pass has placed the card, and taken back before the World steps.
## The same switch keeps a man on his feet in the drawing while the sim has him there (felt).

const FLAG: String = "--cop-low-n45"
const KIND: StringName = &"patrol_cop"
## The aiming sheet -> the same cells with the gun low.
const LOW: Dictionary[String, String] = {
	StreetCopWalk.EIGHT: "cop_patrol_planted8_low_walk.png",
	StreetCopWalk.RUN: "cop_patrol_planted8_low_run.png",
	StreetCopWalk.FOUR: "cop_patrol_planted_low_walk.png",
}
## He looks along the barrel this long after a shot, and after a wind-up he gave up.
const AFTER_SHOT: int = 9
const AFTER_TELL: int = 5

var host: ArenaRigs
var arena: CombatArena
var _aimed: Dictionary[int, int] = {}  # fighter id -> the last tick he was winding up
var _lent: Dictionary[Sprite2D, Texture2D] = {}


## Before the World steps: a kill reads the card he really has.
class Restore:
	extends Node
	var pass_now: CopGunLow

	func _process(_delta: float) -> void:
		pass_now.restore()


static func attach(drawer: RigHost, stage: CombatArena) -> void:
	if not LaunchArgs.on(FLAG) or not drawer is ArenaRigs:
		return
	var view: CopGunLow = CopGunLow.new()
	view.name = "CopGunLow"
	view.host = drawer as ArenaRigs
	view.arena = stage
	view.process_priority = drawer.rigs.process_priority + 6  # after StumbleView
	var back: Restore = Restore.new()
	back.pass_now = view
	back.process_priority = RigTickOrder.WORLD_FIRST - 1
	view.add_child(back)
	drawer.add_child(view)
	for file: String in LOW.values():
		StreetStrips.prefetch(StreetWalkerCards.DIR + ViewMode.shared().art + "/" + file)


## A blow that throws a man flat, drawn on one the sim keeps standing (Tonnage's ground slam, whose
## survivors walk and shoot on): he doubles up on his feet instead.
static func felt(h: Fighter, stage: CombatArena, drawn: StringName) -> StringName:
	if drawn != &"blast" or h.archetype != KIND or not h.alive() or not LaunchArgs.on(FLAG):
		return drawn
	var fx: FighterFx = stage.areas.effect(h) if stage.areas != null else null
	return drawn if fx != null and fx.down_ticks > 0 else &"heavy"


func restore() -> void:
	for card: Sprite2D in _lent:
		if is_instance_valid(card) and LOW.values().has(card.texture.resource_path.get_file()):
			card.texture = _lent[card]
	_lent.clear()


func _process(_delta: float) -> void:
	for h: Fighter in arena.hostiles:
		if h.archetype == KIND and h.alive() and not raised(h):
			var card: Sprite2D = _card(h.id)
			if card != null:
				_lower(card)


## True while his gun is up: a wind-up, the volley to its last round, a moment after it, and while
## he stands loaded with the turn his and waits for a clear line (the wind-up clock knows only an
## opening round with the line clear). Men no squad leads (a scripted formation) keep the
## drawing they had.
func raised(h: Fighter) -> bool:
	var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
	if mind == null or h.has_meta(RangedTell.SCRIPT_DUE):
		return true
	var next: bool = h.burst_left > 0
	if not next and not FoeGaitDrive.gun_down(arena, h):  # he stands: rounds left, or only the line
		next = mind.paused_rounds > 0 or (mind.agent.token and h.cooldown == 0)
	if next or RangedTell.left(h, arena) > 0 or mind.agent.shot_tick == arena.tick:
		_aimed[h.id] = arena.tick
	var shot: int = mind.agent.shot_tick
	if shot >= 0 and arena.tick - shot <= AFTER_SHOT:
		return true
	return _aimed.has(h.id) and arena.tick - _aimed[h.id] <= AFTER_TELL


func _lower(card: Sprite2D) -> void:
	var path: String = card.texture.resource_path
	var file: String = LOW.get(path.get_file(), "")
	if file.is_empty():
		return
	var low: String = path.get_base_dir().path_join(file)
	if not ResourceLoader.exists(low):
		return
	_lent[card] = card.texture
	card.texture = StreetStrips.get_tex(low)


## His whole-figure card, on whichever of the two hosts draws him now.
func _card(id: int) -> Sprite2D:
	var rig: CutRig = host.rigs.rig_for(id)
	var card: Sprite2D = null
	if rig != null:
		card = rig.head_card if StreetWalkerCards.hides_parts(rig) else null
	elif host.wave_cards != null:
		card = host.wave_cards.card_for(id)
	return card if card != null and card.texture != null and not card.centered else null
