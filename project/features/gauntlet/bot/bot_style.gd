class_name BotStyle
extends RefCounted
## wk 04 AI-11: how the gauntlet bot moves while it fights, so each AI change is judged against
## the player it exists to punish. It reshapes only the engage intent's movement (the weapon pick,
## the aim and the trigger stay the brawler's): `brawl` (the default) changes nothing, bit for
## bit; `kite` holds KITE_MIN_M..KITE_MAX_M from its target and backs off a melee foe inside
## KITE_MELEE_M or any foe inside KITE_ANY_M; `rush` sprints straight in to melee reach without
## firing on the way; `camp` walks into the shadow of the nearest cover box (BotCover, within the
## profile's cover_seek_m) against its target and stands there; it moves only when the target's
## line reaches round the box (the shadow is lost) or no box is in reach, and every
## CAMP_HOLD_TICKS it peeks out as the brawler for CAMP_PEEK_TICKS.

const BRAWL: StringName = &"brawl"
const KITE: StringName = &"kite"
const RUSH: StringName = &"rush"
const CAMP: StringName = &"camp"
## Weekend lab: BotDuel reads melee blows, parries them and finishes broken enemies.
const DUEL: StringName = &"duel"
## n43 hunters: stands behind the raised guard for TURTLE_HOLD_TICKS, then brawls for a peek.
const TURTLE: StringName = &"turtle"
## n43 hunters: breaks their line and walks away from where they lost him (BotSlip).
const SLIP: StringName = &"slip"
const ALL: Array[StringName] = [BRAWL, KITE, RUSH, CAMP, DUEL, TURTLE, SLIP]
const TURTLE_NEAR_M: float = 14.0
const TURTLE_HOLD_TICKS: int = 300
const KITE_MIN_M: float = 9.0
const KITE_MAX_M: float = 12.0
const KITE_MELEE_M: float = 5.0
const KITE_ANY_M: float = 4.0
const RUSH_STOP_M: float = 1.4
const CAMP_HOLD_M: float = 0.6
## A camper holds the shadow CAMP_HOLD_TICKS, then fights as the brawler for CAMP_PEEK_TICKS (a
## peek) and goes back: a box that hides him from every foe would otherwise stall the wave.
const CAMP_HOLD_TICKS: int = 180
const CAMP_PEEK_TICKS: int = 90
## The signature bar's "near a cover box" (PLAN AI-11): a camp tick within this of its shadow spot.
const CAMP_NEAR_M: float = 1.0

var id: StringName = BRAWL
## Per-style signals (BotStreetStats reads them): ticks each rule steered.
var kite_backoff_ticks: int = 0
var rush_ticks: int = 0
var camp_hold_ticks: int = 0
## The current wave's signature (BotStyleStats puts it in the wave row; brawl never writes one):
## ticks steered on a live foe, target distance by whole metre, camp ticks near the shadow spot.
var wave_stats: Dictionary = {}
var _camp_clock: int = 0
var _slip: BotSlip = BotSlip.new()


static func named(style: String) -> BotStyle:
	var s: BotStyle = BotStyle.new()
	s.id = StringName(style) if StringName(style) in ALL else BRAWL
	return s


## Reshapes `intent` (from GauntletBot._engage on `foe`); returns it.
func steer(
	intent: GauntletBot.Intent, view: BotView, foe: BotView.Hostile, cover_m: float
) -> GauntletBot.Intent:
	if id == BRAWL or foe == null or view.player().hp <= 0.0:
		return intent
	var me: BotView.Player = view.player()
	var distance: float = me.pos.distance_to(foe.pos)
	_note(distance)
	match id:
		KITE:
			_kite(intent, view, foe, distance)
		RUSH:
			if distance > RUSH_STOP_M:
				intent.move = view.chase(foe)
				intent.sprint = true
				if intent.attack == &"fire":
					intent.attack = &""  # no shooting on the way in: the kill is a melee one
				rush_ticks += 1
		CAMP:
			_camp(intent, view, foe, cover_m)
		DUEL:
			BotDuel.steer(intent, view)
		TURTLE:
			_turtle(intent, distance)
		SLIP:
			_slip.steer(intent, view)
	return intent


func _turtle(intent: GauntletBot.Intent, distance: float) -> void:
	_camp_clock = (_camp_clock + 1) % (TURTLE_HOLD_TICKS + CAMP_PEEK_TICKS)
	if _camp_clock >= TURTLE_HOLD_TICKS or distance > TURTLE_NEAR_M:
		return
	intent.move = Vector2.ZERO
	intent.attack = &"guard"
	intent.slot = &""


func _kite(
	intent: GauntletBot.Intent, view: BotView, foe: BotView.Hostile, distance: float
) -> void:
	var me: BotView.Player = view.player()
	var away: Vector2 = Vector2.ZERO
	for h: BotView.Hostile in view.hostiles():
		if not h.alive:
			continue
		var d: float = me.pos.distance_to(h.pos)
		if d < KITE_ANY_M or (not h.shooter and d < KITE_MELEE_M):
			away += h.pos.direction_to(me.pos) / maxf(d, 0.5)
	if distance < KITE_MIN_M:
		away += foe.pos.direction_to(me.pos)
	if away != Vector2.ZERO:
		intent.move = away.normalized()
		intent.sprint = true
		kite_backoff_ticks += 1
	elif distance > KITE_MAX_M:
		intent.move = view.chase(foe)


func _camp(intent: GauntletBot.Intent, view: BotView, foe: BotView.Hostile, cover_m: float) -> void:
	_camp_clock = (_camp_clock + 1) % (CAMP_HOLD_TICKS + CAMP_PEEK_TICKS)
	if _camp_clock >= CAMP_HOLD_TICKS:
		return  # the peek: the brawler's intent
	var route: BotCover.Route = BotCover.seek(view, foe.pos, cover_m)
	if not is_finite(route.length):
		return
	if route.length <= CAMP_NEAR_M and not wave_stats.is_empty():
		wave_stats.near_cover_ticks += 1
	if route.length <= CAMP_HOLD_M:
		intent.move = Vector2.ZERO
		camp_hold_ticks += 1
	else:
		intent.move = route.step


## A fresh signature row for the next wave (the old row stays with its wave).
func begin_wave() -> Dictionary:
	wave_stats = {
		"id": String(id),
		"ticks": 0,
		"dist_m": {},
		"near_cover_ticks": 0,
		"kills": 0,
		"melee_kills": 0,
	}
	return wave_stats


func _note(distance: float) -> void:
	if wave_stats.is_empty():
		return
	wave_stats.ticks += 1
	var bucket: String = str(mini(floori(distance), 60))
	var hist: Dictionary = wave_stats.dist_m
	var seen: int = hist.get(bucket, 0)
	hist[bucket] = seen + 1
