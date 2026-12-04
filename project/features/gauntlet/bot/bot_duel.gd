class_name BotDuel
extends RefCounted
## Weekend lab: the `duel` play style. It walks up to melee enemies, claws them, guards as a
## blow is about to land (a parry with --stance, a plain block without), steps back from blows
## that cannot be parried and finishes whoever is broken. It shoots anyone else, like the brawler.
## Imperfect by profile: a blow not read is taken, and every press is off by up to MISS_TICKS.

const FIGHT_M: float = 6.0
const FINISH_M: float = 2.8
const STRIKE_M: float = 1.5
## The press aims at the middle of an 8-tick window.
const LEAD_TICKS: int = 4
const MISS_TICKS: int = 5
## The guard stays up this long past the blow, then drops so the next raise can parry.
const HOLD_TICKS: int = 3
const BACK_M: float = 1.2


class Read:
	extends RefCounted
	var seen: bool
	var lead: int


var _rng: RandomNumberGenerator
var _profile: BotProfile
var _reads: Dictionary[int, Read] = {}
var _guard_until: int = -1
var _guard_aim: Vector2


func _init(profile: BotProfile, registry: RngRegistry) -> void:
	_profile = profile
	_rng = registry.stream(&"test_player_duel")


## The guard or the step back this tick's blows ask for; an empty choice when none does.
func defend(view: BotView, tick: int) -> BotDefence.Choice:
	var me: BotView.Player = view.player()
	var choice: BotDefence.Choice = BotDefence.Choice.new()
	var live: Dictionary[int, Read] = {}
	for foe: BotView.Hostile in view.hostiles():
		if foe.blow_ticks < 0:
			continue
		var read: Read = _reads.get(foe.id, null)
		if read == null:
			read = Read.new()
			read.seen = _rng.randf() < _profile.tells_read
			read.lead = LEAD_TICKS + _rng.randi_range(-MISS_TICKS, MISS_TICKS)
		live[foe.id] = read
		var near: bool = me.pos.distance_to(foe.pos) <= foe.blow_reach_m + me.radius + 0.3
		if not read.seen or not near:
			continue
		if not foe.parryable:
			if foe.blow_ticks < 20:
				choice.action = &"roll" if me.can_roll else &""
				choice.move = foe.pos.direction_to(me.pos)
		elif foe.blow_ticks <= maxi(read.lead, 0) and me.can_guard:
			_guard_until = tick + maxi(read.lead, 0) + HOLD_TICKS
			_guard_aim = me.pos.direction_to(foe.pos)
	_reads = live
	if choice.action == &"" and tick <= _guard_until and me.can_guard:
		choice.action = &"guard"
		choice.aim = _guard_aim
	return choice


## Reshapes the brawler's `intent`: to a broken foe first, then to a melee foe nearby.
static func steer(intent: GauntletBot.Intent, view: BotView) -> void:
	var me: BotView.Player = view.player()
	if me.form != &"base":
		return
	var prey: BotView.Hostile = null
	var best: float = INF
	for foe: BotView.Hostile in view.hostiles():
		var d: float = me.pos.distance_to(foe.pos)
		if not foe.alive or d > FIGHT_M or (foe.shooter and not foe.broken and foe.blow_ticks < 0):
			continue
		var score: float = d - (FIGHT_M if foe.broken else 0.0)
		if score < best:
			best = score
			prey = foe
	if prey == null:
		return
	var distance: float = me.pos.distance_to(prey.pos)
	var dir: Vector2 = me.pos.direction_to(prey.pos)
	var reach: float = FINISH_M if prey.broken else STRIKE_M
	intent.aim = dir
	intent.reach = distance
	intent.slot = &""
	intent.attack = &"melee" if distance <= reach and (prey.broken or prey.blow_ticks < 0) else &""
	if distance > BACK_M:
		intent.move = view.chase(prey)
	else:
		intent.move = Vector2.ZERO
