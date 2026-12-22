class_name GauntletPilot
extends InputSource
## For --bot the scene loads res://features/gauntlet/bot/gauntlet_bot.gd when it exists,
## otherwise GauntletWalker. Both extend this class and have a zero-argument constructor.
## configure(profile, pick_policy, seed) precedes bind(run, session), then sample(tick) drives
## the session and pick(offered) returns an index into the offer. Without --bot input is live.
## At wave close, wave_counters() supplies optional rolls/form_seconds
## when the street has no measurement. reset_wave_counters() then starts a fresh interval.

## n43 run: how a bot reads the road: &"random" (the default), &"safe" (least risk) or &"loud"
## (most risk), or a goal's id (that goal whenever it is on offer). Set by the entry's --route.
var route_policy: StringName = &"random"
var _profile: StringName = &"average"
var _pick_policy: StringName = &"random"
var _pick_rng: RandomNumberGenerator = RngRegistry.new(0).stream(&"gauntlet_picks")
var _route_rng: RandomNumberGenerator = RngRegistry.new(0).stream(&"gauntlet_route_picks")


func configure(p_profile: StringName, pick_policy: StringName, seed: int) -> void:
	_profile = p_profile
	_pick_policy = pick_policy
	_pick_rng = RngRegistry.new(seed).stream(&"gauntlet_picks")
	_route_rng = RngRegistry.new(seed).stream(&"gauntlet_route_picks")


func bind(_run: GauntletRun, _session: ArenaSession) -> void:
	pass


func pick(offered: Array[StringName]) -> int:
	if offered.is_empty():
		return -1
	return _pick_rng.randi_range(0, offered.size() - 1) if _pick_policy == &"random" else 0


## n43 run: the index of the block to walk into next.
func route(ways: Array[RouteBlock]) -> int:
	if ways.is_empty():
		return -1
	if route_policy == &"random":
		return _route_rng.randi_range(0, ways.size() - 1)
	var best: int = 0
	for i: int in ways.size():
		if ways[i].goal.id == route_policy:
			return i
		var better: int = ways[i].risk() - ways[best].risk()
		if better * (1 if route_policy == &"loud" else -1) > 0:
			best = i
	return best


## wk 02 CL-10: what to buy at this offer: &"reroll", &"extra" or &"" (none, the default).
func spend(_waves: GauntletWaves) -> StringName:
	return &""


func profile() -> StringName:
	return _profile


func wave_counters() -> Dictionary:
	return {}


func reset_wave_counters() -> void:
	pass
