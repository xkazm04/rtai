class_name RivetTrack
extends RefCounted
## Copies Rivet's state into the pit each tick. Aim lead and FoeSigStill read `pit.rivet_vel`:
## the per-second delta of his position over consecutive ticks (zero after a tick gap, so a
## respawn or a paused hook never reads as a dash).


static func feed(pit: EnemyPit, arena: CombatArena) -> void:
	pit.rivet_vel = Vector2.ZERO
	if pit.tick > 0 and arena.tick == pit.tick + 1:
		pit.rivet_vel = (arena.rivet.pos - pit.rivet_pos) * SimClock.TICK_RATE
	pit.tick = arena.tick
	pit.rivet_pos = arena.rivet.pos
	pit.rivet_radius = arena.rivet.radius_m
