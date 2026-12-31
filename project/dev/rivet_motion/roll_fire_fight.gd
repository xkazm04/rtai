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
