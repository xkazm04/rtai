class_name WarShell
extends RefCounted
## n45 war-shell (render only, `--war-stomp-n45`): the war machine's cannon without a ring on the
## floor. The machine leans into the shot while its barrel charges and is thrown back by it, smoke
## stays at the mouth, the shell is a real case with smoke behind it, and a soft shadow without an
## edge grows and darkens where it comes down. WarStompDust throws the ground up as far as it hits.
## The simulation bursts the shell on Rivet anywhere on its line, so it never flies above his head.

const ID: StringName = &"war_cannon"
## The barrel's mouth in the attack sheets (px of the 288 px cell from the soles' middle), by facing
## column. The last one of the 55 degree sheet is hidden behind the body.
const MOUTH_P70: PackedVector2Array = [
	Vector2(65, -85), Vector2(68, -78), Vector2(77, -113), Vector2(70, -148), Vector2(40, -160)
]
const MOUTH_P55: PackedVector2Array = [
	Vector2(58, -63), Vector2(83, -71), Vector2(88, -128), Vector2(84, -151), Vector2(30, -150)
]
## The flight: its height at the barrel and what it rises on the way (m; Rivet stands 1.8), and
## the metres after which it has left the barrel's side for the line it hits on.
const FROM_M: float = 1.2
const RISE_M: float = 0.3
const JOIN_M: float = 3.0
## The case (m), nose to tail, and how thick.
const LONG_M: float = 1.3
const WIDE_M: float = 0.5
const TRAIL: int = 12
const TRAIL_GAP_M: float = 0.42
const NOSE: Color = Color("#e8502a")
const SMOKE: Color = Color("#cfc6b6")
## The shadow where it lands: its radius (m) at the shot and at the landing, how dark its middle is.
const SHADE_M: Vector2 = Vector2(0.9, 1.9)
const SHADE_DARK: Vector2 = Vector2(0.4, 0.85)
const SHADE_STEPS: int = 10
## The share of it that is all dark; without it the shadow was read as an old stain.
const CORE: float = 0.45
## The body: it leans into the aim, is thrown back by the shot, and is up again in SPRING ticks.
const BRACE: float = 0.06
const KICK: float = 0.2
const SPRING: float = 26.0
const FLASH_TICKS: int = 4
const MOUTH_TICKS: float = 50.0
const PUFFS: int = 7


static func is_shell(s: Shot) -> bool:
	return s.weapon == ID and not s.from_rivet


## The cannon's body while it charges or has just fired; `row` = the sheet's own rule.
static func pose(mind: SquadMind, tick: int, row: int) -> WarStomp.Pose:
	var e: EnemyAgent = mind.agent
	if e.state == EnemyAgent.State.WINDUP:
		return brace(1.0 - float(e.timer) / float(maxi(e.arch.telegraph_ticks, 1)), e.facing, row)
	return kicked(tick - e.shot_tick, e.facing, row)


static func brace(t: float, facing: Vector2, row: int) -> WarStomp.Pose:
	var p: WarStomp.Pose = WarStomp.Pose.new()
	var k: float = smoothstep(0.0, 0.4, t)
	p.row = row
	p.tilt = facing.x * k * BRACE + 0.01 * smoothstep(0.6, 1.0, t) * sin(t * 160.0)
	p.tall = lerpf(1.0, 0.95, k)
	return p


static func kicked(age: int, facing: Vector2, row: int) -> WarStomp.Pose:
	var p: WarStomp.Pose = WarStomp.Pose.new()
	var left: float = 1.0 - clampf(float(age) / SPRING, 0.0, 1.0)
	p.row = 2 if age < FLASH_TICKS else row
	p.tilt = -facing.x * KICK * left * left
	p.tall = 1.0 - lerpf(0.06, 0.14, absf(facing.y)) * left * left
	return p


## Where the barrel's mouth of `h` is drawn (m).
static func mouth(h: Fighter) -> Vector2:
	var face: Vector2i = RigHeadCard.frame_of(h.facing.angle())
	var spots: PackedVector2Array = MOUTH_P55 if ViewMode.shared().art == "p55" else MOUTH_P70
	var sheets: CastCards.Sheets = CastCards.current(h.archetype)
	var k: float = FoeWarCardView.HEIGHT_M / FoeWarCardView.BODY_PX
	k *= sheets.body_scale if sheets != null else 1.0
	var at: Vector2 = spots[face.x] * k
	return h.pos + Vector2(-at.x if face.y != 0 else at.x, at.y / ViewMode.shared().ground_k())


## The shell's height (m) at share `k` of its way.
static func high(k: float) -> float:
	return FROM_M * (1.0 - k * k) + 4.0 * RISE_M * k * (1.0 - k)


static func share(s: Shot) -> float:
	var went: float = s.origin.distance_to(s.pos)
	return went / maxf(went + s.left_m, 0.01)


## Where it is drawn (m) after `went` metres of its line; `from` = the mouth it left (INF: gone).
static func spot(s: Shot, went: float, from: Vector2) -> Vector2:
	var whole: float = maxf(s.origin.distance_to(s.pos) + s.left_m, 0.01)
	var lift: Vector2 = _up(high(clampf(went / whole, 0.0, 1.0)))
	var at: Vector2 = s.origin + s.vel.normalized() * went + lift
	if from.is_finite():
		at += (from - s.origin - _up(FROM_M)) * clampf(1.0 - went / JOIN_M, 0.0, 1.0)
	return at


## The shadow's radius (m) and the darkness of its middle at share `k` of the shell's way.
static func shade(k: float) -> Vector2:
	return Vector2(
		lerpf(SHADE_M.x, SHADE_M.y, k), lerpf(SHADE_DARK.x, SHADE_DARK.y, smoothstep(0.0, 0.8, k))
	)


## Under the bodies: the shadow where each shell comes down, dark in the middle, no edge.
static func shadows(ci: CanvasItem, arena: CombatArena) -> void:
	for shot: Shot in arena.shots:
		if not is_shell(shot) or not shot is FoeRocketFlight.Round:
			continue
		var shell: FoeRocketFlight.Round = shot
		var s: Vector2 = shade(share(shell))
		var each: float = 1.0 - pow(1.0 - s.y, 1.0 / SHADE_STEPS)
		for i: int in SHADE_STEPS:
			var r: float = (
				s.x * lerpf(CORE, 1.0, float(i + 1) / SHADE_STEPS) * BossView.INK_PX_PER_M
			)
			ci.draw_circle(BossView.ink_px(shell.target), r, Color(BossView.INK_INK, each))


## Over the bodies: the shell with the smoke behind it.
static func fly(ci: CanvasItem, s: Shot, arena: CombatArena) -> void:
	var from: Vector2 = Vector2.INF
	for h: Fighter in arena.hostiles:
		if h.id == s.shooter_id:
			from = mouth(h)
	var went: float = s.origin.distance_to(s.pos)
	for i: int in range(TRAIL, 0, -1):
		var back: float = went - LONG_M * 0.5 - TRAIL_GAP_M * float(i)
		if back < 0.0:
			continue
		var old: float = float(i) / float(TRAIL)
		var wob: Vector2 = Vector2.from_angle(back * 7.0) * 0.16 * old
		_puff(ci, spot(s, back, from) + wob, lerpf(0.15, 0.42, old), 0.75 * (1.0 - old))
	var at: Vector2 = spot(s, went, from)
	_case(ci, at, (spot(s, went + 0.3, from) - at).angle(), arena.tick)


## Smoke rolls out of the mouth and climbs after the shot.
static func smoke(ci: CanvasItem, h: Fighter, mind: SquadMind, tick: int) -> void:
	var e: EnemyAgent = mind.agent
	var gun: bool = mind.walker != null and mind.walker.attack != null
	if not gun or mind.walker.attack.melee or e.state != EnemyAgent.State.RECOVER:
		return
	var at: Vector2 = mouth(h)
	for i: int in PUFFS:
		var t: float = (float(tick - e.shot_tick) - 2.0 * float(i)) / MOUTH_TICKS
		if t <= 0.0 or t >= 1.0:
			continue
		var out: float = 1.0 - (1.0 - t) * (1.0 - t)
		var side: Vector2 = h.facing.orthogonal() * 0.5 * sin(float(i) * 2.4)
		var way: Vector2 = (h.facing * lerpf(1.3, 0.4, float(i) / PUFFS) + side) * out
		_puff(ci, at + way + _up(0.9 * t), lerpf(0.2, 0.5, out), 0.85 * (1.0 - t))


static func _puff(ci: CanvasItem, at: Vector2, r: float, a: float) -> void:
	ci.draw_circle(
		BossView.ink_px(at), r * BossView.INK_PX_PER_M + 2.0, Color(BossView.INK_INK, a * 0.5)
	)
	ci.draw_circle(BossView.ink_px(at), r * BossView.INK_PX_PER_M, Color(SMOKE, a))


static func _case(ci: CanvasItem, at: Vector2, angle: float, tick: int) -> void:
	var l: float = LONG_M * 0.5 * BossView.INK_PX_PER_M
	var w: float = WIDE_M * 0.5 * BossView.INK_PX_PER_M
	ci.draw_set_transform(BossView.ink_px(at), angle)
	var lick: float = l * (1.7 + 0.15 * float(tick % 3))
	var flame: PackedVector2Array = [
		Vector2(-l, -w * 0.6), Vector2(-lick, 0.0), Vector2(-l, w * 0.6)
	]
	ci.draw_colored_polygon(flame, FoeTurretView.AMBER)
	var case: PackedVector2Array = [
		Vector2(-l, -w * 0.75),
		Vector2(-l * 0.8, -w),
		Vector2(l * 0.3, -w),
		Vector2(l * 0.75, -w * 0.6),
		Vector2(l, 0.0),
		Vector2(l * 0.75, w * 0.6),
		Vector2(l * 0.3, w),
		Vector2(-l * 0.8, w),
		Vector2(-l, w * 0.75)
	]
	var ring: PackedVector2Array = case + PackedVector2Array([case[0], case[1]])
	ci.draw_polyline(ring, EnemyRoundLook.LARGE_RIM, 9.0, true)
	ci.draw_colored_polygon(case, FoeTurretView.STEEL)
	ci.draw_colored_polygon(PackedVector2Array([case[2], case[3], case[4], case[5], case[6]]), NOSE)
	ci.draw_rect(Rect2(-l * 0.55, -w, l * 0.25, w * 2.0), FoeTurretView.AMBER)
	ci.draw_rect(Rect2(-l * 0.85, w * 0.35, l * 1.15, w * 0.5), Color(BossView.INK_INK, 0.35))
	ci.draw_polyline(ring, BossView.INK_INK, 4.0, true)
	ci.draw_set_transform(Vector2.ZERO, 0.0)


static func _up(h_m: float) -> Vector2:
	return ViewMode.shared().lift_px(h_m) / SimConst.PX_PER_M
