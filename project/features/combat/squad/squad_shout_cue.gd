class_name SquadShoutCue
extends RefCounted
## n39 squad, round 4: the call's sound. When a cop calls the fallback or the push (SquadCall's
## `calls` rises), `squad_call` plays at him: two whoops of the police siren, the street's one
## police signal. Render side: reads the squad, writes nothing. Nothing plays with the flag off
## (no tactics, no call).

const CUE: StringName = &"squad_call"

var _seen: Dictionary[SquadCall, int] = {}
var _road_calls: int = 0  # n43 run: the caller of a route block brings a group


## One view frame: plays the cue once per new call. `play` is (id, pos_m, tick).
func step(arena: CombatArena, play: Callable) -> void:
	var orders: RouteOrders = RouteOrders.of(arena)
	if orders != null and orders.calls > _road_calls:
		_road_calls = orders.calls
		play.call(CUE, orders.call_at, arena.tick)
	var squad: ArenaSquad = arena.squad_ai
	var tactics: SquadTactics = squad.pit.tactics if squad != null else null
	if tactics == null:
		return
	for call: SquadCall in [tactics.rally.call, tactics.rally.push.call]:
		var before: int = _seen.get(call, 0)
		_seen[call] = call.calls
		if call.calls > before:
			var h: Fighter = _fighter(arena, call.caller)
			if h != null:
				play.call(CUE, h.pos, arena.tick)


static func _fighter(arena: CombatArena, id: int) -> Fighter:
	for h: Fighter in arena.hostiles:
		if h.id == id and h.alive():
			return h
	return null
