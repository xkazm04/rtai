class_name GunplayHook
extends ArenaHook
## Lane gunplay in the arena (station `gunplay_range`, data/tables/arena_stations/gunplay.json):
## `--weapon=<weapons.json id>` arms Rivet with that table gun (GunHand) on the arena's real
## CombatArena, so every behaviour of the row runs on the arena's fighters (FightAreas: splash,
## knockdown, burn panic, fire patches, chain, stun), the pit's contractors tell their bursts
## (GuardTell) and every landed round goes through the shared HitLink (knockback slide). Without
## --weapon the arena keeps its own Gloria and GuardBrain, so the arena's scenarios do not move.
## A bot (--bot=...) holds the trigger, so a semi gun re-taps (GunHand.tap). `--cam=fight` (dev
## capture; in the pit it moves the focus, on the city block it leans the view only) frames Rivet
## and the hostile he fights (FightCam), view only.
## `--lone` (dev capture, the 04:00 readability rule) makes every pit wave one guard, so each
## kill is filmed on a victim standing alone (a dev run that does not replay, like --start).
## n45: the weapon wheel starts with bare hands and puts the launch's weapon away, and a bot knows
## no key for it: under a bot the hook draws it. Blades and the rifle are taken the same way. What
## is asked for and not in his hand after GIVEN_TICKS says so once.

const GIVEN_TICKS: int = 90
var weapon: StringName = &""
var link: HitLink = null
var _arena: CombatArena = null
var _cam: FightCam = null
var _view: CollectCallView = null
var _lone: bool = false
var _kills_seen: int = 0
var _bot: bool = false


func setup(stage: ArenaStage, ctx: WorldContext) -> void:
	var bot: bool = false
	var row: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--weapon="):
			weapon = StringName(arg.substr(9))
		row = arg.substr(9) if arg.begins_with("--victim=") else row
		bot = bot or arg.begins_with("--bot=")
	if weapon == &"":
		return
	if "--lone" in OS.get_cmdline_user_args() and stage.pit != null:
		lone(stage.pit)
		_lone = true
		victim(row)
	_bot = bot
	var table: WeaponTable = WeaponTable.shipped()
	var other: bool = weapon == RivetCarry.RIFLE or weapon in MeleeTable.weapon_ids()
	if not table.weapons.has(weapon) and not other:
		Log.warn("gunplay", "arena: no weapon %s in weapons.json; the arena keeps Gloria" % weapon)
		weapon = &""
		return
	_arena = stage.arena
	_arena.gun = null if other else GunHand.make(table, weapon, ctx.rng.stream(&"gunplay"))
	if _arena.gun != null:
		_arena.gun.tap = bot
	_arena.rivet.weapon = weapon  # rivet-arsenal: the claw holds and draws the gun it fires
	_arena.guard_tell = GuardTell.from_table(table)
	# no rig: the camera side of each hit is the view's FeelCam (CollectCallView), not the sim's
	link = HitLink.make(_arena, HitFeel.shipped(), table)
	Log.info("gunplay", "arena: Rivet holds the table %s" % weapon)


## n11 it20 (dev capture, film.mjs --victim): the lone guard is drawn as card row `row` (a
## StreetDeadPlan.CLASS_OF row), so a thug's or a riot cop's fall can be filmed; "" = the cop.
static func victim(row: String) -> void:
	StreetCrowdCards.victim = row
	if not row.is_empty():
		Log.info("gunplay", "lone victim %s" % row)


## One guard per pit wave, every wave (the lone-victim capture).
static func lone(pit: ArenaPit) -> void:
	pit.first_wave = 1
	pit.grow = 0
	pit.max_wave = 1


func step(stage: ArenaStage, tick: int) -> void:
	if link != null:
		link.step()
		link.hold = 0
		if tick <= GIVEN_TICKS:
			_give(stage, tick)
	if _lone and stage.pit.kills > _kills_seen:  # the capture's cut points
		_kills_seen = stage.pit.kills
		Log.info("gunplay", "lone kill %d at tick %d" % [_kills_seen, tick])
	if _cam != null:
		var at: Vector2 = _cam.step(_arena, tick)
		if _view.city != null:  # a view-only lean: city.focus (chunk streaming) stays on Rivet
			_view.city_lean_m = at - _arena.rivet.pos
		else:
			_view.focus = at


## Draws the launch's weapon for a bot; a player is told once where the wheel has put it.
func _give(stage: ArenaStage, tick: int) -> void:
	var carry: RivetCarry = stage.pilot.carry if stage.pilot != null else null
	if _arena == null or carry == null or _arena.rivet.weapon == weapon:
		return
	var slot: int = carry.slot_of(weapon)
	if _bot and slot >= 0 and tick < GIVEN_TICKS:
		draw(stage, weapon)
	elif tick == GIVEN_TICKS:
		var line: String = "arena: --weapon=%s is not in his hand (he holds %s): slot key %d"
		var held: String = "nothing" if _arena.rivet.weapon == &"" else str(_arena.rivet.weapon)
		Log.warn("gunplay", line % [weapon, held, slot + 1])


## Puts the carried `id` in his hand past the wheel, which starts with bare hands and puts a
## launch's weapon away; nothing while he holds it, or before the wheel has made its carry.
static func draw(stage: ArenaStage, id: StringName) -> void:
	var carry: RivetCarry = stage.pilot.carry if stage.pilot != null else null
	if carry == null or stage.arena.rivet.weapon == id or carry.slot_of(id) < 0:
		return
	carry.select(carry.slot_of(id), stage.arena, id)


func attach_view(view: Node) -> void:
	var cc: CollectCallView = view as CollectCallView
	if _arena == null or cc == null:
		return
	if "--cam=fight" in OS.get_cmdline_user_args():
		_view = cc
		_cam = FightCam.new()
		if _lone:
			_cam.lean = FightCam.LONE_LEAN
			_cam.max_lean_m = FightCam.LONE_MAX_LEAN_M
			_cam.hold_ticks = FightCam.LONE_HOLD_TICKS
		if cc.city != null:  # leans the view only (city_lean_m)
			_cam.max_lean_m = minf(_cam.max_lean_m, FightCam.CITY_MAX_LEAN_M)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(link.hits if link != null else -1)


func telemetry() -> Dictionary:
	if _arena == null:
		return {}
	var out: Dictionary = {"weapon": String(weapon)}
	out["shots"] = _arena.gun.shots_fired if _arena.gun != null else 0
	out["hits"] = link.hits
	out["kills"] = link.kills
	var a: FightAreas = _arena.areas
	if a != null:
		out["knockdowns"] = a.knockdowns
		out["ignitions"] = a.ignitions
		out["chain_hits"] = a.chain_hits
	return out
