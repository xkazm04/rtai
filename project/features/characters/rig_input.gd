class_name RigInput
extends RefCounted
## Copies one RigFeed row into a full rig: velocity, facing, aim, flags, and a clip started this
## tick (punch, roll, death, shoot, hit). The rig moves to the row's position (the sim owns it).

## n7-melee: a strike starts `late` ticks in (pack_strike), so the rig is out at full reach on the
## sim's hit tick, which the hit-stop then holds (its before, from 0, retired with --strike-sync).


static func apply(rig: CutRig, feed: RigFeed, i: int) -> void:
	rig.global_position = feed.pos[i]
	rig.vel_in = feed.vel[i]
	rig.face_to = feed.face[i]
	rig.aim_at = feed.aim[i]
	RollFire.rise(rig, feed, i)  # n45
	rig.gun_out = feed.has_flag(i, RigFeed.Flag.GUN_OUT) and not rig.clips.rolling()
	rig.aiming = rig.gun_out and feed.has_flag(i, RigFeed.Flag.AIMING)
	rig.aim_tell = feed.has_flag(i, RigFeed.Flag.AIM_TELL)
	rig.contact_steps = feed.contacts(i)
	rig.clips.fleeing = feed.has_flag(i, RigFeed.Flag.FLEE)
	rig.clips.down = feed.has_flag(i, RigFeed.Flag.DOWN)
	if feed.has_flag(i, RigFeed.Flag.DEAD):
		rig.clips.die(feed.clip_arg[i] > 0.5)
	elif rig.clips.death_t >= 0.0 and feed.kinds[i] == BodyPlan.Kind.RIVET:
		revive(rig)
	match feed.clip[i] as RigClips.Clip:
		RigClips.Clip.PUNCH:
			rig.clips.punch(maxi(1, int(feed.clip_arg[i])))
		RigClips.Clip.ROLL:
			var roll_s: float = feed.clip_arg[i]
			rig.clips.roll(roll_s if roll_s > 0.0 else RigClips.ROLL_S)
			RivetDodge.begin(rig, Vector2.from_angle(rig.face_to))  # n44: his dodge faces its way
		RigClips.Clip.SHOOT:
			rig.clips.shoot(feed.clip_arg[i] if feed.clip_arg[i] != 0.0 else 1.0)
		RigClips.Clip.HIT:
			rig.clips.hit(rig, Vector2.from_angle(feed.clip_arg[i]))
		RigClips.Clip.DEATH:
			rig.clips.die(feed.clip_arg[i] > 0.5)
		RigClips.Clip.STRIKE:
			strike(rig, int(feed.clip_arg[i]))
		_:
			pass


## Packs a strike (ticks of windup, active, recovery < 64 each; arm 0..2; `late` 0..15 = the sim
## ticks of the windup already gone when the view sees it) into one clip_arg float (24 bits: exact
## in a float32).
static func pack_strike(windup: int, active: int, recovery: int, arm: int, late: int = 0) -> float:
	var w: int = clampi(windup, 0, 63)
	var a: int = clampi(active, 0, 63)
	var r: int = clampi(recovery, 0, 63)
	var l: int = clampi(late, 0, 15) << 20
	return float(w | (a << 6) | (r << 12) | (clampi(arm, 0, 3) << 18) | l)


## A melee hit seen `tick_in` ticks into its windup, packed: the windup gone is tick_in + 1 (seen
## one step in, drawn one behind: measured in the arena's claw reel).
static func pack_hit(h: MeleeHit, arm: int, tick_in: int) -> float:
	var late: int = tick_in + 1
	return pack_strike(h.windup, h.active, h.recovery, arm, late)


static func strike(rig: CutRig, packed: int) -> void:
	var dt: float = SimClock.TICK_DT
	var w: float = float(packed & 63) * dt
	var a: float = float((packed >> 6) & 63) * dt
	var r: float = float((packed >> 12) & 63) * dt
	rig.clips.strike(rig, w, a, r, (packed >> 18) & 3)
	rig.clips.strike_t = float((packed >> 20) & 15) * dt  # n7-melee: in step with the sim's hit
	rig.clips.strike_hold = RivetWindup.hold_s(rig)


## d9-rivet: Rivet respawns on the same rig (the arena's hub, the stage's Toner Room): his row
## alive again ends the death clip the DEAD flag latched, so he stands up instead of lying in his
## sprawl while he walks. Other kinds keep their corpse (a dead row never turns live for them).
static func revive(rig: CutRig) -> void:
	rig.clips.death_t = -1.0
	rig.dead = false
	rig.c_sprawl = 0.0
	if rig.react != null and rig.react.dying:
		rig.react.clear()
		rig.modulate = Color.WHITE
