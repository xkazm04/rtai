class_name TapeTrace
extends RefCounted
## The last ticks of a tape in words: what Rivet did and where each fighter of the fault's kind was.
## `node tools/fuzz/fuzz.mjs why <tape>` prints it.

const FLAG: String = "--trace"

var _session: GauntletSession
var _kind: String


func _init(session: GauntletSession, kind: String) -> void:
	_session = session
	_kind = kind


## After a tick: one line for Rivet, one for each body of the kind.
func line() -> void:
	var stage: ArenaStage = _session.stage
	var pilot: StagePilot = stage.pilot
	var rivet: Fighter = stage.arena.rivet
	var melee: String = String(pilot.melee.weapon_id) if pilot.melee.busy() else "-"
	var move: String = PlayerMotion.Phase.keys()[pilot.motion.phase]
	Log.info(
		"trace",
		(
			"%d rivet %s hp %.0f %s swing %s form %s deploy %d %s weapon %s"
			% [
				_session.tick() - 1,
				rivet.pos,
				rivet.hp,
				move,
				melee,
				pilot.ghosts.forms.form_id(),
				pilot.ghosts.deploy.phase,
				pilot.ghosts.deploy.form,
				rivet.weapon
			]
		)
	)
	for foe: Fighter in stage.arena.hostiles:
		if FuzzBodyRules.kind_of(foe) == _kind and foe.alive():
			Log.info("trace", "    %d %s %s" % [foe.id, _kind, _body(foe)])


func _body(foe: Fighter) -> String:
	var arena: CombatArena = _session.stage.arena
	var age: int = arena.tick - foe.hurt_tick
	var text: String = "%s hp %.0f/%.0f" % [foe.pos, foe.hp, foe.max_hp]
	text += " hurt %d ago" % age if age < 60 else ""
	text += " swing %d" % foe.swing_left if foe.swing_left > 0 else ""
	var mind: SquadMind = arena.squad_ai.minds.get(foe.id)
	if mind != null:
		var state: String = EnemyAgent.State.keys()[mind.motion]
		var e: EnemyAgent = mind.agent
		text += " %s vel %s goal %s" % [state, e.vel, mind._destination]
		text += " sees %s token %s cooldown %d shot %d" % [e.sees, e.token, e.cooldown, e.shot_tick]
	return text
