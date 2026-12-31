class_name ReachWatch
extends ArenaHook
## n45 shell-shadow (dev): each blow that took hp from Rivet by its reach. One row: tick, blow, how
## far his middle was from the blow's middle, its reach, and the clear floor (m) between his body's
## edge and what is drawn: what told it as it landed, and the blow itself in the picture the hit
## freezes (Servo: the nearest over LOOK_TICKS); negative = it covers him. `gone` = he stood in
## the drawn tell when it began and was out of it as it landed. The drawn sizes are the draw
## code's own numbers; Servo's parts are asked of his rig.

const LOOK_TICKS: int = 8
const BODY_M: float = 1.0  # Servo's trunk and one pad, half as wide as drawn
const PAD_M: float = 0.7


class Open:
	extends RefCounted
	var row: Dictionary
	var at: Vector2
	var r: float
	var left: int = LOOK_TICKS
	var near: float = INF


var boss: BossHook = null
var rig: LookRig = null
var rows: Array[Dictionary] = []
var _hp: float = -1.0
var _was: bool = false  # the blow had landed before this tick
var _landed: int = 0
var _open: Array[Open] = []  # Servo's: his nearest part over the next ticks
var _began: Dictionary[KrumpStrikes.Shell, float] = {}
var _told: float = INF


func step(stage: ArenaStage, _tick: int) -> void:
	var r: Fighter = stage.arena.rivet
	var f: BossFight = boss.fight
	var hurt: bool = _hp >= 0.0 and r.hp < _hp - 0.001
	_hp = r.hp
	var now: bool = f.landed and not _was
	_was = f.landed
	if f.moves is KrumpMoves:
		_krump(f, f.moves as KrumpMoves, r, hurt, now)
	elif hurt:
		_servo(f, f.moves as ServoMoves, r, now)


## The shadow's reach toward `to` (an ellipse, KrumpTells.fall), for a hit of `reach`.
static func shadow_m(reach: float, to: Vector2) -> float:
	var d: Vector2 = to.normalized() if to.length() > 0.01 else Vector2.RIGHT
	return reach * KrumpTells.SHADOW_K / Vector2(d.x, d.y / KrumpFloor.FLAT).length()


static func burst_m(reach: float) -> float:
	return KrumpShellBurst.core_m(reach) if KrumpCall.on() else reach * 0.7


func _krump(f: BossFight, m: KrumpMoves, r: Fighter, hurt: bool, now: bool) -> void:
	var s: KrumpStrikes = m.strikes
	for shell: KrumpStrikes.Shell in s.shells:
		if shell.wait <= 0 and not _began.has(shell):
			_began[shell] = _shadow_gap(shell.at, s.table.strike_radius_m, r)
	var a: BossAttack = f.attack
	if a != null and f.state == BossFight.State.WINDUP and f.t <= 1:
		_told = _shadow_gap(f.origin, a.radius_m, r)
	var fell: bool = s.landed > _landed
	_landed = s.landed
	if not hurt:
		return
	if fell:
		var began: float = INF
		for shell: KrumpStrikes.Shell in _began:
			began = _began[shell] if s.burst.has(shell.at) else began
		_shell(&"later shell", s.burst[0], s.table.strike_radius_m, r, began)
	elif a != null and a.id == KrumpMoves.AIRSTRIKE and now:
		_shell(&"first shell", f.origin, a.radius_m, r, _told)
	elif a != null and a.shape == BossAttack.Shape.CIRCLE and now:
		var to: Vector2 = r.pos - f.origin
		var row: Dictionary = _row(a.id, to, a.radius_m, r)
		# KrumpFloor's dust of a stomp: 1.4 of three body radii, flat, and a puff of a fifth.
		var wide: float = f.body.radius_m * 3.0
		var d: Vector2 = to.normalized()
		var ring: float = wide * 1.4 / Vector2(d.x, d.y / KrumpFloor.FLAT).length()
		row["burst"] = _cm(to.length() - r.radius_m - ring)
		row["tell"] = _cm(to.length() - r.radius_m - f.body.radius_m)


func _shell(id: StringName, at: Vector2, reach: float, r: Fighter, began: float) -> void:
	var row: Dictionary = _row(id, r.pos - at, reach, r)
	row["tell"] = _cm(_shadow_gap(at, reach, r))
	row["burst"] = _cm(at.distance_to(r.pos) - r.radius_m - burst_m(reach))
	row["gone"] = began < 0.0 and _shadow_gap(at, reach, r) > 0.0
	if KrumpShellFall.on():
		row["shadow"] = row["tell"]
		row["tell"] = _cm(minf(_grit_gap(at, reach, r), _shadow_gap(at, reach, r)))
		row["burst"] = _cm(_earth_gap(at, reach, r))
	row["to"] = [_cm(r.pos.x - at.x), _cm(r.pos.y - at.y)]


## To the nearest streak of grit that runs at him, at the end of its run.
static func _grit_gap(at: Vector2, reach: float, r: Fighter) -> float:
	var near: float = INF
	for i: int in KrumpShellFall.GRITS:
		var tip: Vector2 = KrumpShellFall.grit(at, i, reach)
		var p: Vector2 = Geometry2D.get_closest_point_to_segment(
			r.pos - at, tip * KrumpShellFall.GRIT_FROM_K, tip
		)
		near = minf(near, p.distance_to(r.pos - at) - r.radius_m)
	return near


static func _earth_gap(at: Vector2, reach: float, r: Fighter) -> float:
	var pts: PackedVector2Array = KrumpShellFall.earth(at, reach, 0.0)
	var me: Vector2 = r.pos - at
	var near: float = 0.0 if Geometry2D.is_point_in_polygon(me, pts) else INF
	for i: int in pts.size():
		var p: Vector2 = Geometry2D.get_closest_point_to_segment(me, pts[i - 1], pts[i])
		near = minf(near, p.distance_to(me))
	return near - r.radius_m


static func _shadow_gap(at: Vector2, reach: float, r: Fighter) -> float:
	var shadow: float = shadow_m(reach, r.pos - at)
	if KrumpShellFall.on():
		shadow = reach * KrumpTells.SHADOW_K
	return at.distance_to(r.pos) - r.radius_m - shadow


func _row(id: StringName, to: Vector2, reach: float, r: Fighter) -> Dictionary:
	var row: Dictionary = {"tick": boss.fight.now(), "blow": id, "off": _cm(to.length())}
	row["reach"] = _cm(reach + r.radius_m)
	rows.append(row)
	return row


func _servo(f: BossFight, m: ServoMoves, r: Fighter, now: bool) -> void:
	for b: ServoParcels.Blast in m.swarm.parcels.blasts:
		if b.pos.distance_to(r.pos) > b.radius_m + r.radius_m:
			continue
		var id: StringName = &"crate" if not b.fire else &"bomb"
		id = &"dive" if b.radius_m == m.swarm.tuning.dive_blast_m else id
		var blown: Dictionary = _row(id, r.pos - b.pos, b.radius_m, r)
		blown["tell"] = _cm(b.pos.distance_to(r.pos) - r.radius_m - m.swarm.tuning.crate_m * 0.5)
		blown["burst"] = _cm(b.pos.distance_to(r.pos) - r.radius_m - b.radius_m)
		return
	if f.attack == null or not now:
		return
	var a: BossAttack = f.attack
	var reach: float = a.radius_m if a.shape == BossAttack.Shape.CIRCLE else a.range_m
	var row: Dictionary = _row(a.id, r.pos - f.origin, reach, r)
	var o: Open = Open.new()
	o.row = row
	o.at = r.pos
	o.r = r.radius_m
	_open.append(o)


## Servo's rig has been drawn for this tick.
func drawn() -> void:
	for o: Open in _open:
		var near: float = o.at.distance_to(rig.body_at) - BODY_M
		for i: int in 2:
			near = minf(near, o.at.distance_to(rig.pads_at[i]) - PAD_M)
		for fall: Vector3 in rig.legs.falls:
			if fall.z < 0.0:  # the ring of dust where he landed (ServoTread._dust)
				near = minf(near, o.at.distance_to(Vector2(fall.x, fall.y)) - 1.75)
		if not o.row.has("tell"):
			o.row["parts"] = _cm(near - o.r)  # n45 servo-slam: his own parts, without the floor's
		near = minf(near, FloorWatch.floor_gap(rig.slam, o.at, boss.fight.now()))
		if not o.row.has("tell"):
			o.row["tell"] = _cm(near - o.r)
		o.near = minf(o.near, near - o.r)
		o.row["burst"] = _cm(o.near)
		o.left -= 1
	_open = _open.filter(func(o: Open) -> bool: return o.left > 0)


static func _cm(v: float) -> float:
	return snappedf(v, 0.01)


func write_state(_out: StreamPeerBuffer) -> void:
	pass
