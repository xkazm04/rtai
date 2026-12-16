class_name CastCardPose
extends RefCounted
## A fighter's render sample. A full rig uses its own gait and reactions. An off-pool card keeps
## the same loadout and uses distance travelled and the fighter's last damaging tick.

const META: StringName = &"cast_card_pose"
## The single shot tick has its own drawing. Hold recovery briefly as he starts relocating.
const RECOVERY_TICKS: int = 6

var actor_id: int
var sheets: CastCards.Sheets
var tick: int
var resumed: bool = false
var rest_at: Vector2 = Vector2.INF
var last_step: int = -1
var flinch: HumanCardFlinch
var attack: int = -1
var run_velocity: Vector2 = Vector2.ZERO
var contact_step: bool = false
var contact_steps: FoeHandoff
var hit_hold: float = 0.0
var death_length: float = 0.3
var opens_on_hit: bool = true
var walked: float = 0.0
var previous: Vector2 = Vector2.INF
var _observed: int = -1
var _moving: bool


func track_contact(feed: RigFeed, i: int) -> void:
	var moving: bool = feed.vel[i].length() > StreetWalkerCards.MOVING
	contact_steps = feed.contacts(i)
	observe_step(contact_steps != null, tick, moving)


## A steering command into solid scenery must not put a stationary actor on the run sheet.
## Multiple renders of a single simulation tick retain the first sample.
func observe_step(active: bool, now: int, moving: bool) -> void:
	contact_step = active
	if now != _observed:
		_observed = now
		_moving = moving
	if contact_step and not _moving:
		run_velocity = Vector2.ZERO


static func attack_frame(tell_left: int, lock_ticks: int, shot_age: int) -> int:
	if tell_left > 0:
		return 1 if tell_left <= lock_ticks else 0
	if shot_age == 0:
		return 2
	if shot_age > 0 and shot_age <= RECOVERY_TICKS:
		return 3
	return -1


func travel(to: Vector2) -> void:
	if previous.is_finite():
		walked += previous.distance_to(to)
	previous = to


## The end of these action sheets is a grounded rest drawing. Select before
## placement so the feet belong to this drawing even at a distance or on a mirror.
func stance(h: Fighter, arena: CombatArena, action_row: int) -> int:
	if h.archetype not in [&"contractor", &"robot_thug", &"robot_gunner"]:
		return action_row
	if h.archetype == &"contractor":
		resumed = _resumes(h, arena, action_row)
	if not StreetPerformance.showing(h, arena, "shape"):
		return action_row
	if not rest_at.is_finite() or h.pos.distance_squared_to(rest_at) > 0.00002:
		last_step = arena.tick
		rest_at = h.pos
	if action_row >= 0 or arena.tick - last_step < 4:
		return action_row
	if arena.squad_ai.gaits.close.striking(h.id):
		return action_row
	return 3


## A new commitment can arrive before the full flinch has expired. Respect
## the first impact and any real stun. A second hit interrupts the new cue.
func _resumes(h: Fighter, arena: CombatArena, action_row: int) -> bool:
	var age: int = arena.tick - h.hurt_tick
	if (
		h.hurt_tick < 0
		or age <= 0
		or age >= HumanCardFlinch.HEAVY_TICKS + HumanCardFlinch.RECOVER_TICKS
	):
		return false
	if not StreetPerformance.showing(h, arena, "timing"):
		return false
	var mind: SquadMind = arena.squad_ai.minds.get(h.id)
	if mind == null or arena.tick < mind.stun_until:
		return false
	if mind.agent.shot_tick > h.hurt_tick:
		return true
	return action_row in [0, 1] and age >= 4


func bind(rig: CutRig) -> bool:
	if rig.head_card == null or of(rig) == self:
		return false
	rig.head_card.set_meta(META, self)
	return true


static func of(rig: CutRig) -> CastCardPose:
	var card: Sprite2D = rig.head_card
	if card == null or not card.has_meta(META):
		return null
	var pose: CastCardPose = card.get_meta(META)
	return pose if pose.actor_id == rig.actor_id else null


static func strip(rig: CutRig) -> String:
	var pose: CastCardPose = of(rig)
	return pose.path_for(rig) if pose != null else StreetWalkerCards.strip_of(rig)


func living_hit(now: int) -> String:
	return flinch.frame(now, sheets.hit) if flinch != null and not resumed else ""


func path_for(rig: CutRig) -> String:
	if flinch != null and not StreetWalkerFall.down(rig):
		var hit: String = living_hit(tick)
		if not hit.is_empty():
			return hit
	if not resumed and rig.react != null and rig.react.active():
		if not StreetWalkerHit.grid_of(rig, "cop/head_swat").is_empty():
			return sheets.hit
	if StreetWalkerFall.down(rig):
		return sheets.fall
	if RiotAttackCard.cast_strike(rig, sheets.strike):
		return sheets.strike
	return sheets.attack if attack >= 0 else locomotion()


func locomotion() -> String:
	return sheets.walk if run_velocity.is_zero_approx() else sheets.run


## Seed the support from the simulation heading before a new travel sheet draws its first
## contact. An uninitialised landing would move the sole while the foot is still down.
func prime_run(contact: StreetCopWalk.Contact, path: String) -> void:
	if path != sheets.run or contact.last.is_finite():
		return
	contact.travel = run_velocity.normalized()
	var distance: float = contact.step_m * SimConst.PX_PER_M * (contact.drawings >> 1)
	contact.registered.touchdown(contact.travel, distance)
	contact.registered.eased_landing = contact.registered.landing


static func prime_rig_contact(rig: CutRig, contact: StreetCopWalk.RigContact) -> void:
	if contact.last.is_finite():
		return
	contact.travel = rig.vel_in.normalized()
	var pose: CastCardPose = of(rig)
	if pose != null:
		pose.prime_run(contact, contact.sprite.texture.resource_path)


static func face_hit(rig: CutRig, card: Sprite2D, pose: CastCardPose) -> void:
	if (
		pose != null
		and pose.flinch != null
		and pose.living_hit(pose.tick) == card.texture.resource_path
	):
		StreetWalkerHit.face(card, pose.flinch.direction)
	elif rig.react != null:
		StreetWalkerHit.face(card, rig.react.dir.rotated(rig.facing))


static func row(rig: CutRig, stride: int) -> int:
	var pose: CastCardPose = of(rig)
	var striking: bool = RiotAttackCard.row(rig, rig.head_card, -1) >= 0
	if pose != null and pose.attack >= 0 and not striking:
		return pose.attack
	return RiotAttackCard.row(rig, rig.head_card, stride)


static func rest_row(rig: CutRig) -> String:
	var pose: CastCardPose = of(rig)
	return "" if pose != null else StreetWalkerCards.row_of(rig)
