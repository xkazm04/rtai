extends "res://dev/rivet_motion/stop_fight.gd"
## n45 roll-fire (dev): one of RollFire's fights: RollFireBot with `gun` in his hand throughout.

const GIVE_EVERY: int = 10

var gun: StringName
var watch: RollFireLog


func _bot() -> GauntletPilot:
	return RollFireBot.new()


func _open_view(film: bool) -> void:
	super._open_view(film)
	watch = RollFireLog.attach(self, session.stage, cast, view.fx_view)
	watch.want = gun
	if RollFireBot.knock > 0:
		var lying: Knock = Knock.new(cast.rigs, session.stage.arena)
		lying.process_priority = cast.process_priority
		cast.add_child(lying)


func _process(_d: float) -> void:
	super._process(0.0)
	if session == null:
		return
	var stage: CollectCallStage = session.stage
	stage.arena.rivet.hp_floor = 1.0
	var carry: RivetCarry = stage.pilot.carry
	var away: bool = carry != null and stage.arena.rivet.weapon != gun
	if away and stage.tick % GIVE_EVERY == 5:
		carry.take(gun, stage.arena)
		carry.select(carry.slot_of(gun), stage.arena, gun)


## What RivetKnockFeed writes for a Rivet whom a car has hit, without the car.
class Knock:
	extends Node
	var _rigs: CharacterRigs
	var _arena: CombatArena

	func _init(rigs: CharacterRigs, arena: CombatArena) -> void:
		_rigs = rigs
		_arena = arena

	func _process(_d: float) -> void:
		var rig: CutRig = _rigs.rig_for(_arena.rivet.id)
		if rig == null or _rigs.feed.count == 0:
			return
		if not RollFireBot.lies(_arena.tick):
			rig.remove_meta(RivetKnock.KNOCK)
			return
		_rigs.feed.flags[0] = _rigs.feed.flags[0] | RigFeed.Flag.DOWN
		if not rig.has_meta(RivetKnock.KNOCK):
			rig.set_meta(RivetKnock.KNOCK, Vector3(1.0, 0.0, float(_arena.tick)))
