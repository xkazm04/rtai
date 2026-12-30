class_name EnemyMuzzleArt
extends RefCounted
## n32-melee: a patrol cop's pistol puffs a small round flash, a SWAT rifle throws a long
## three-pointed star. Presentation only: the weapon is read off the round that just left.

const MATCH_M: float = 2.5
const MATCH_RAD: float = 0.1


## The look of the hostile round a flash (GunFx.enemy_flashes: x, y, tick, angle) belongs to.
static func look_of(shots: Array[Shot], ef: Vector4) -> EnemyRoundLook.Look:
	var s: Shot = round_of(shots, ef)
	return EnemyRoundLook.for_weapon(s.weapon) if s != null else null


static func round_of(shots: Array[Shot], ef: Vector4) -> Shot:
	var at: Vector2 = Vector2(ef.x, ef.y)
	for s: Shot in shots:
		if s.from_rivet or s.pos.distance_to(at) > MATCH_M:
			continue
		if absf(angle_difference(s.vel.angle(), ef.w)) <= MATCH_RAD:
			return s
	return null


static func draw(
	ci: CanvasItem, look: EnemyRoundLook.Look, at: Vector2, ang: float, age: int
) -> void:
	var shrink: float = 1.0 - 0.2 * float(age)
	var pts: PackedVector2Array = PackedVector2Array()
	if look.flash == EnemyRoundLook.Look.Flash.PUFF:
		for i: int in 10:
			var a: float = TAU * float(i) / 10.0
			@warning_ignore("return_value_discarded")
			pts.append(Ink.px(at + Vector2.from_angle(a) * look.flash_m * shrink))
	else:
		for i: int in 6:
			var a: float = ang + TAU * float(i) / 6.0
			var r: float = 0.1
			if i % 2 == 0:
				r = look.flash_m if i == 0 else look.flash_m * 0.45
			@warning_ignore("return_value_discarded")
			pts.append(Ink.px(at + Vector2.from_angle(a) * r * shrink))
	ShotDraw.flash(ci, pts, 3.0, true)


## Every live hostile flash (GunFx.enemy_flashes): its weapon's own, else a four-point amber star.
static func draw_all(
	ci: CanvasItem, flashes: Array[Vector4], shots: Array[Shot], tick: int
) -> void:
	for ef: Vector4 in flashes:
		var look: EnemyRoundLook.Look = look_of(shots, ef)
		if look != null:
			var at: Vector2 = ShotLift.star_at(ef)
			at += FoeGunnerMuzzle.to_tip(round_of(shots, ef), ShotLift.up_m())  # n45
			draw(ci, look, at, ef.w, tick - int(ef.z))
		else:
			_star(ci, ShotLift.star_at(ef), ef.w, 0.45 - 0.1 * float(tick - int(ef.z)), tick)


static func _star(ci: CanvasItem, at: Vector2, ang: float, r: float, tick: int) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 8:
		var k: float = r if i % 2 == 0 else r * 0.3
		@warning_ignore("return_value_discarded")
		pts.append(
			Ink.px(at + Vector2.from_angle(ang + TAU * float(i) / 8.0 + 0.1 * float(tick % 2)) * k)
		)
	ShotDraw.flash(ci, pts, 3.0, true)
