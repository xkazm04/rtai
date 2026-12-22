extends Node
## n43 street (dev): one gauntlet block, the camera nailed down. Rivet stands in the road; at
## `--street-foes-at` seconds a squad walks in and opens fire, he answers from where he stands, and
## the block is left alone afterwards. The same seed gives the same fight with --street-n43 on and
## off. `--street-block=<n>` starts n blocks down the street, `--street-foes=0` sends nobody,
## `--street-rain-at=<s>` (with --sky-n39=rain) holds the rain back until then.
## Usage: node tools/dev/run.mjs project/dev/n43_street/street_fixed.tscn -- --street-n43=on

const KNOWN_FLAGS: PackedStringArray = [
	"--street-seed",
	"--street-block",
	"--street-foes-at",
	"--street-foes",
	"--street-zoom",
	"--street-rain-at"
]
const FOE_AT_M: Array[Vector2] = [
	Vector2(10.0, -2.0), Vector2(11.5, 1.6), Vector2(9.4, 3.4), Vector2(12.6, -3.6)
]

var session: GauntletSession
var view: GauntletView
var _hand: Hand = Hand.new()
var _args: ArenaArgs
var _sent: bool = false
var _cast: ArenaRigs = ArenaRigs.new()


## Stands still and shoots whoever is nearest, a second after they came.
class Hand:
	extends InputSource
	var stage: ArenaStage = null
	var from: int = 1 << 30

	func sample(tick: int) -> TickInput:
		if stage == null:
			return TickInput.new()
		var me: Vector2 = stage.arena.rivet.pos
		var foe: Fighter = null
		for h: Fighter in stage.arena.hostiles:
			if h.alive() and (foe == null or h.pos.distance_to(me) < foe.pos.distance_to(me)):
				foe = h
		if foe == null:
			return TickInput.new(PlayerCommand.pack_aim(Vector2.RIGHT, stage.pilot.actions))
		var bits: int = PlayerCommand.pack_aim(foe.pos - me, stage.pilot.actions)
		if tick >= from:
			bits |= 1 << stage.pilot.actions.bit(&"fire")
		return TickInput.new(bits)


func _ready() -> void:
	_args = ArenaArgs.parse()
	var run: GauntletRun = GauntletRun.new()
	run.seed = _args.text("--street-seed", "1").to_int()
	session = GauntletSession.open_street(Events, Data, run, _hand)
	_hand.stage = session.stage
	var rivet: Fighter = session.stage.arena.rivet
	for i: int in _args.text("--street-block", "0").to_int():
		rivet.pos.x = session.street.current().end_x() + 1.0
		session.step()
	var block: GauntletSegment = session.street.current()
	rivet.pos = Vector2(block.start_x + block.length_m * 0.42, 0.6)
	rivet.max_hp = 1.0e5  # he is only the reason for the noise here
	rivet.hp = rivet.max_hp
	if not session.bonuses.apply({"kind": "weapon", "ref": &"machine_pistol"}):
		Log.error("street_fixed", "no weapon")
	add_child(session.world)
	view = GauntletView.new(session.street)
	view.px_per_m = _args.number("--street-zoom", SimConst.PX_PER_M)
	view.focus = Vector2(rivet.pos.x + 3.0, -1.6)
	view.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(view)
	view.hud_view.visible = false
	add_child(_cast)
	if not _cast.attach(session.stage, view, session.world.context()):
		Log.error("street_fixed", "rigs did not attach")
	if _cast.ghost_view != null:
		_cast.ghost_view.hud.visible = false
	Log.info("street_fixed", "block %s, %s" % [block.id, block.dressing["front"]])


func _process(_delta: float) -> void:
	if _args.text("--street-rain-at", "") != "":
		var begun: float = session.tick() * SimClock.TICK_DT - _args.number("--street-rain-at", 0.0)
		StreetWear.rain_amt = clampf(begun / 2.5, 0.0, 1.0)
		StreetWear.wet = clampf(begun / 8.0, 0.0, 1.0)
	var at: int = roundi(_args.number("--street-foes-at", 4.0) * SimClock.TICK_RATE)
	if _sent or session.tick() < at:
		return
	_sent = true
	_hand.from = session.tick() + 70
	var arena: CombatArena = session.stage.arena
	for i: int in mini(_args.text("--street-foes", "4").to_int(), FOE_AT_M.size()):
		var pos: Vector2 = arena.rivet.pos + FOE_AT_M[i]
		var cop: Fighter = arena.squad_ai.spawn_member(arena, pos, &"patrol_cop")
		cop.pos = pos
