class_name KronkSway
extends RefCounted
## The magnet hangs from the jib on a cable (render only, stepped on sim ticks): it follows the
## pose KronkPoses gives it late, swings past and settles, so the boom trails a turn and a
## lurch instead of being bolted to his facing. Where a blow needs it exactly (the drop, the
## sweep's active window, stuck in the ground) the view asks for `rigid`. It also carries what
## the view found out for the drawing: how live the magnet is, jammed, a hit's flash, the
## trunk's lean at the shoulder.

## The pull toward the pose per tick, and the swing kept per tick (a 0.55 s period, some sway).
const STIFF: float = 0.035
const KEEP: float = 0.8

## Ground x, y (m) and height (m).
var at: Vector3 = Vector3.ZERO
var live: float = 0.0
var dead: bool = false
var flash: float = 0.0
## While the magnet is stuck in the ground: the share of that time left (0 = not stuck), and
## how near the jam is (0..1): the view's open ring and its pips.
var stuck_k: float = 0.0
var jam_k: float = 0.0
var lean_px: Vector2 = Vector2.ZERO
var _vel: Vector3 = Vector3.ZERO
var _set: bool = false


## `pinned`: over the floor it is exactly at the pose (a hunting ring: its shadow must be where
## the blow will land), only its height swings on the cable.
func step(pose: Vector3, ticks: int, rigid: bool, pinned: bool = false) -> void:
	if rigid or not _set:
		at = pose
		_vel = Vector3.ZERO
		_set = true
		return
	for i: int in ticks:
		_vel = _vel * KEEP + (pose - at) * STIFF
		at += _vel
	if pinned:
		at = Vector3(pose.x, pose.y, at.z)
		_vel = Vector3(0.0, 0.0, _vel.z)


## One view frame of `f` (`ticks` sim ticks on): where the magnet `m` has swung to and how it
## looks (live through a tell that uses it, dead while jammed, a hit's flash).
func follow(f: BossFight, m: KronkMagnet, ticks: int) -> void:
	dead = m != null and m.jammed(f.now())
	var rigid: bool = f.state == BossFight.State.ACTIVE or (m != null and m.stuck)
	rigid = rigid or KronkWind.rigid(f)
	var hunting: bool = f.state == BossFight.State.WINDUP and KronkPoses.hitch_at(f) > 0
	step(KronkPoses.limp(f) if dead else KronkPoses.magnet(f), ticks, rigid, hunting and not dead)
	flash = 0.0
	if m != null and m.hit_tick >= 0:
		flash = clampf(1.0 - float(f.now() - m.hit_tick) / 8.0, 0.0, 1.0)
	stuck_k = 0.0
	if m != null and m.stuck:
		var total: int = f.attack.active + m.tuning.magnet_stuck_ticks
		var gone: int = f.t if f.state == BossFight.State.ACTIVE else f.attack.active + f.t
		stuck_k = clampf(1.0 - float(gone) / float(maxi(total, 1)), 0.0, 1.0)
		jam_k = clampf(m.jam / maxf(m.tuning.magnet_jam_hp, 0.001), 0.0, 1.0)
	var a: BossAttack = f.attack
	live = 1.0 if f.state == BossFight.State.TRANSITION and not dead else 0.0
	if m != null and a != null and a.id in m.tuning.magnet_rows:
		if f.state == BossFight.State.WINDUP:
			live = float(f.t) / float(maxi(a.windup, 1))
		elif f.state == BossFight.State.ACTIVE:
			live = 1.0
	live = KronkWind.lit(f, live, dead)
