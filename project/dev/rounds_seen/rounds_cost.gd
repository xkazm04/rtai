class_name RoundsCost
extends RefCounted
## n45 rounds-seen: what forty rounds in the air cost to draw. The fight stands still, forty rounds
## fly round Rivet, and blocks of FRAMES frames are drawn off and on in turn, so a load that comes
## and goes falls on both. Logs the median frame of each side in ms.

const ROUNDS: int = 40
const FRAMES: int = 60
const BLOCKS: int = 12


static func forty(at: Vector2) -> Array[Shot]:
	var shots: Array[Shot] = []
	for i: int in ROUNDS:
		var s: Shot = Shot.new()
		s.from_rivet = false
		s.weapon = &"pistol" if i % 2 == 0 else &"rifle"
		s.vel = Vector2.from_angle(TAU * float(i) / ROUNDS) * 20.0
		s.origin = at
		s.pos = at + s.vel.normalized() * (3.0 + float(i % 5))
		shots.append(s)
	return shots


## Draws the blocks; `turn` switches the look on or off.
static func measure(fx: FxView, turn: Callable) -> void:
	var arena: CombatArena = fx.stage.arena
	var shots: Array[Shot] = arena.shots
	var vsync: DisplayServer.VSyncMode = DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	arena.shots = forty(arena.rivet.pos)
	var spent: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array()]
	for block: int in BLOCKS:
		turn.call(block % 2 == 1)
		for frame: int in FRAMES:
			var from: int = Time.get_ticks_usec()
			fx.queue_redraw()
			await RenderingServer.frame_post_draw
			if frame >= 5:  # the first frames of a block belong to the change
				@warning_ignore("return_value_discarded")
				spent[block % 2].append(float(Time.get_ticks_usec() - from) / 1000.0)
	arena.shots = shots
	DisplayServer.window_set_vsync_mode(vsync)
	for side: PackedFloat32Array in spent:
		side.sort()
	var line: String = "forty rounds: off %.3f ms, on %.3f ms (median of %d frames)"
	@warning_ignore("integer_division")
	var mid: int = spent[0].size() / 2
	Log.info("rounds_seen", line % [spent[0][mid], spent[1][mid], spent[0].size()])
