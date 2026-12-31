class_name HitFelt
extends CanvasLayer
## n45 (--hit-felt-n45, off by default): a blow is felt in a boss arena as it is in the street.
## Counted (tools/hits/hit_count.mjs): the street, survival and the free roam answer every hit on
## Rivet with the red edge and a push of the camera (CombatOverlays); the arena never mounted
## them, so a shell of Krump's worth a quarter of his health moved nothing. There this layer
## brings the same HitTone and FeelCam.hurt, with the same numbers. In every mode a hard blow
## (HARD_SHARE of his health) also costs him oil, which hung on Events.player_hit and so came from
## the tazer alone; a round is a nick and spills none. Steady fire tints and never pushes.
## Listens to CombatArena.damaged, emits nothing (quests count player_hit). View only.

const FLAG: String = "--hit-felt-n45"
const NODE_NAME: StringName = &"HitFelt"
## The impact layer calls a hit hard from the same share (its ring, his plating).
const HARD_SHARE: float = HitSpray.HARD_SHARE
## Light hits push at most once in so many ticks: a push lasts nine, a stream must not hold it.
const LIGHT_REST_TICKS: int = 8
## Its own event (player_hit) already spills his oil.
const TAZER: StringName = &"robo-tazer"
const BURN: StringName = &"burn"

var tone: HitTone = HitTone.new()
var settings: PlayerSettings = null
## False where CombatOverlays already tints and pushes: there only the oil is his.
var reacts: bool = true
var _arena: CombatArena = null
var _blood: CombatBlood = null
## Callable() -> FeelCam: the view makes its feel camera on its first frame.
var _cam_of: Callable
var _pushed: int = -LIGHT_REST_TICKS


## Null with the flag off, and once per `host` (the view; CombatOverlays.feel_hits calls it).
static func attach(host: Node, arena: CombatArena, blood: CombatBlood, cam_of: Callable) -> HitFelt:
	if not LaunchArgs.on(FLAG) or host.has_node(NodePath(NODE_NAME)):
		return null
	var h: HitFelt = make(arena, blood, cam_of)
	host.add_child(h)
	return h


static func make(arena: CombatArena, blood: CombatBlood, cam_of: Callable) -> HitFelt:
	var h: HitFelt = HitFelt.new()
	h.name = NODE_NAME
	h.layer = RenderLayers.canvas(&"world_ui")
	h.settings = PlayerSettings.shared()
	h._arena = arena
	h._blood = blood
	h._cam_of = cam_of
	h.tone.tick_of = func() -> int: return arena.tick
	h.add_child(h.tone)
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(h._on_damaged)
	return h


## True for a hit that moves the camera at `tick`, the last push having been at `pushed`.
static func pushes(share: float, weapon: StringName, tick: int, pushed: int) -> bool:
	if weapon == BURN or RobotHitJolt.shipped().class_of(weapon) == BURN:
		return false
	return share >= HARD_SHARE or tick - pushed >= LIGHT_REST_TICKS


## True for a blow that costs him oil.
static func spills(share: float, weapon: StringName) -> bool:
	return share >= HARD_SHARE and weapon != TAZER


func _on_damaged(v: Fighter, lost: float, weapon: StringName, _at: Vector2, _k: float) -> void:
	if v != _arena.rivet:
		return
	var share: float = lost / maxf(v.max_hp, 0.001)
	if spills(share, weapon) and _blood != null and _blood.bleeds():
		_blood.hit_robot(v.pos * SimConst.PX_PER_M)
	if not reacts or not settings.hit_reaction:
		return
	tone.hit(lost, v.max_hp)
	var cam: FeelCam = _cam_of.call()
	if cam == null or not pushes(share, weapon, _arena.tick, _pushed):
		return
	var along: Vector2 = v.hurt_dir if v.hurt_dir != Vector2.ZERO else -v.facing
	if cam.hurt(lost, v.max_hp, along, _arena.tick):
		_pushed = _arena.tick
