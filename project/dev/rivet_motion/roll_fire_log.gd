class_name RollFireLog
extends Node
## n45 roll-fire (dev): every round of Rivet's against the picture of the tick it leaves in: what he
## was doing, whether the picture holds a weapon, how far the round's drawn line starts from
## the drawn muzzle, and the ticks a flash is drawn or a flame jumps while no weapon is. It reads.

const FAR_M: float = 0.25
## PlayerMotion.Phase in words.
const PHASES: PackedStringArray = ["free", "roll", "rising", "vault", "dash"]

var want: StringName
var rounds: Dictionary[String, int] = {}
var bare: Dictionary[String, int] = {}
var far: Dictionary[String, int] = {}
var no_point: Dictionary[String, int] = {}
## While the picture holds no weapon: ticks with a flash, ticks with a flame over FAR_M off its
## place, and the most it was off (m).
var flash_bare: int = 0
var root_far: int = 0
var worst: float = 0.0
var rolls: int = 0
var told: PackedStringArray = []
## The drawings with a weapon whose muzzle nobody measured, and the rounds that left over them.
var blind: Dictionary[String, int] = {}
var _stage: CollectCallStage
var _cast: ArenaRigs
var _fx: CanvasItem
var _held: RivetHeldView
var _last: int = -1
var _shots: int = 0
var _tip: Vector2 = Vector2.INF
## The rounds in the air when he last had a gun in his hand.
var _ours: Array[Shot] = []


static func attach(
	host: Node, stage: CollectCallStage, cast: ArenaRigs, fx: CanvasItem
) -> RollFireLog:
	var out: RollFireLog = RollFireLog.new()
	out._stage = stage
	out._cast = cast
	out._fx = fx
	out.process_priority = 100
	host.add_child(out)
	for node: Node in host.find_children("*", "", true, false):
		if node is RivetHeldView:
			out._held = node
	return out


func _process(_delta: float) -> void:
	var arena: CombatArena = _stage.arena
	var rig: CutRig = _cast.rigs.rig_for(arena.rivet.id) if arena != null else null
	if rig == null or rig.head_card == null or arena.tick == _last:
		return
	_last = arena.tick
	rolls = _stage.pilot.motion.rolls
	var gun: GunHand = arena.gun
	var fired: int = gun.shots_fired if gun != null else _stage.shots_fired
	if arena.rivet.weapon != want:
		_shots = fired
		return
	var armed: bool = _drawn(rig)
	var doing: String = _doing(rig)
	if fired > _shots:
		_round(arena, armed, doing, fired - _shots)
	_shots = fired
	if armed:
		_tip = HeldMuzzle.at_m(_fx, Vector2.INF)
		_ours = arena.shots.duplicate()
		return
	flash_bare += int(_flash(arena))
	var most: float = 0.0
	for s: Shot in _ours:
		if (
			s in arena.shots
			and s.from_rivet
			and s.spec != null
			and s.spec.kind == WeaponSpec.Kind.CONE
			and _tip.is_finite()
		):
			most = maxf(most, _jump(s))
	root_far += int(most > FAR_M)
	worst = maxf(worst, most)


## A flash is drawn in this tick: a table gun's (WeaponFxArt), the rifle's stand-in (BareGunFx).
func _flash(arena: CombatArena) -> bool:
	if arena.gun != null:
		var t: Trigger = arena.gun.trigger
		var age: int = t.spec.interval_ticks - t.cooldown
		var young: bool = age >= 0 and age < WeaponFxArt.FLASH_TICKS
		return arena.gun.shots_fired > 0 and young and not RollFire.tumbles()
	for s: Shot in arena.shots:
		var id: StringName = BareGunFx.stand_in(s)
		if id == &"" or WeaponFxArt.art().muzzle_fx(id) == &"":
			continue
		var w: CombatTuning.Weapon = arena.tuning.weapon(s.weapon)
		var flew: float = maxf(w.range_m - s.left_m, 0.0)
		if BareGunFx.flashes(s, roundi(flew / maxf(w.speed_mps * SimClock.TICK_DT, 0.001))):
			return true
	return false


## How far a flame is drawn from where the muzzle it left would have it, metres.
func _jump(s: Shot) -> float:
	var went: float = s.origin.distance_to(s.pos)
	var line0: Vector2 = s.origin + ShotLift.up_m()
	var pull: float = clampf(1.0 - went / ShotLift.JET_CONVERGE_M, 0.0, 1.0)
	var due: Vector2 = ShotLift.up_m() + (_tip - line0) * pull
	return due.distance_to(ShotLift.jet(_fx, s, went))


func _round(arena: CombatArena, armed: bool, doing: String, n: int) -> void:
	rounds[doing] = rounds.get(doing, 0) + n
	var off: float = _off(arena)
	if not armed:
		bare[doing] = bare.get(doing, 0) + n
		var m: PlayerMotion = _stage.pilot.motion
		var row: String = "%d %s phase %d tick %d" % [arena.tick, doing, m.phase, m._phase_tick]
		@warning_ignore("return_value_discarded")
		told.append(row)
	elif is_inf(off):
		no_point[doing] = no_point.get(doing, 0) + n
		var card: Sprite2D = _cast.rigs.rig_for(arena.rivet.id).head_card
		var sheet: String = str(card.get_meta(RivetFrames.ON, "")).trim_prefix(RivetStrips.DIR)
		var cell: String = "%s:%d" % [sheet, card.frame]
		blind[cell] = blind.get(cell, 0) + n
	elif off > FAR_M:
		far[doing] = far.get(doing, 0) + n


## Metres from the drawn muzzle to where the newest round's line is drawn from; INF without one.
func _off(arena: CombatArena) -> float:
	var s: Shot = null
	for shot: Shot in arena.shots:
		s = shot if shot.from_rivet else s
	if not HeldMuzzle.fresh() or s == null:
		return INF
	var tip: Vector2 = HeldMuzzle.at_m(_fx, Vector2.ZERO)
	var from: Vector2 = s.origin + ShotLift.up_m()
	if s.spec == null:  # BareGunFx: a line on the ground, beside the aim's
		var across: Vector2 = s.vel.normalized().orthogonal()
		return absf((tip - s.origin).dot(across) - WeaponFxArt.GUN_SIDE_M)
	if s.spec.kind == WeaponSpec.Kind.THROWN:
		return tip.distance_to(from)
	if s.spec.kind == WeaponSpec.Kind.CONE:
		return tip.distance_to(s.origin + ShotLift.jet(_fx, s, 0.0))
	var side: Vector2 = s.vel.normalized().orthogonal() * WeaponFxArt.GUN_SIDE_M
	return tip.distance_to(from + side + ShotLift.to_muzzle(_fx, s, 0.0, ShotLift.up_m()))


## The figure's own sheet carries the weapon, or the loose part is laid on him.
func _drawn(rig: CutRig) -> bool:
	if _held != null and _held._sprite != null and _held._sprite.is_visible_in_tree():
		return true
	var hands: bool = RivetDodge.shows(rig) or RivetKnock.shows(rig.head_card)
	return rig.gun_out and RivetFrames.owns_weapon(rig) and not hands


func _doing(rig: CutRig) -> String:
	var m: PlayerMotion = _stage.pilot.motion
	var out: String = "hurt" if rig.clips.hit_t > 0.0 else "free"
	if rig.clips.strike_t >= 0.0 or _stage.pilot.melee.busy():
		out = "swing"
	if rig.clips.down or rig.dead:
		out = "down"
	if m.phase != PlayerMotion.Phase.FREE:
		out = PHASES[m.phase]
	if m.vault.frame >= 0:
		out = "vault"
	return "car" if GhostNumberKeys.in_car(_stage) else out


func line() -> String:
	var by: PackedStringArray = []
	for key: String in rounds:
		var row: Array = [key, rounds[key], bare.get(key, 0), far.get(key, 0), no_point.get(key, 0)]
		@warning_ignore("return_value_discarded")
		by.append("%s %d/%d/%d/%d" % row)
	var head: String = "%-16s rolls %3d flash_bare %3d flame_off %3d worst %.2f m | "
	return head % [want, rolls, flash_bare, root_far, worst] + ", ".join(by)
