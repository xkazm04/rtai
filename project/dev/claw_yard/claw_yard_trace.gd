class_name ClawYardTrace
extends Node
## One CSV row a drawn frame: the drawn claw, the drawn body it should be holding, their gap (m on
## screen, at the art's own scale). Reads the picture's own nodes, writes nothing to the game.

const HEAD: String = "frame,tick,hit,tick_in,sheet,cell,foe,alive,claw_x,claw_y,body_x,body_y,gap_m"

var _file: FileAccess
var _arena: CombatArena
var _cast: ArenaRigs
var _n: int = 0
var _finished: Fighter = null


static func open(path: String, arena: CombatArena, cast: ArenaRigs) -> ClawYardTrace:
	var t: ClawYardTrace = ClawYardTrace.new()
	t._file = FileAccess.open(path, FileAccess.WRITE)
	t._arena = arena
	t._cast = cast
	t.process_priority = 2000
	if t._file != null:
		@warning_ignore("return_value_discarded")
		t._file.store_line(HEAD)
	return t


func _process(_delta: float) -> void:
	var rig: CutRig = _cast.rigs.rig_for(_arena.rivet.id)
	if rig == null or rig.head_card == null or _file == null:
		return
	_n += 1
	var foe: Fighter = _foe()
	if foe == null:
		return
	var combo: MeleeCombo = _cast.stage.pilot.melee.combo
	var card: Sprite2D = rig.head_card
	var claw: Vector2 = claw_of(rig)
	var body: Vector2 = body_of(foe)
	var row: Array = [_n, _arena.tick, combo.hit_index, combo.tick_in]
	row.append(str(card.get_meta(RivetFrames.ON, "")).get_file())
	row.append_array([card.frame, foe.archetype, int(foe.alive())])
	row.append_array([snappedf(claw.x, 0.1), snappedf(claw.y, 0.1)])
	row.append_array([snappedf(body.x, 0.1), snappedf(body.y, 0.1)])
	row.append(snappedf(claw.distance_to(body) / SimConst.PX_PER_M, 0.01))
	@warning_ignore("return_value_discarded")
	_file.store_line(",".join(row.map(func(v: Variant) -> String: return str(v))))


func _foe() -> Fighter:
	for i: int in range(_arena.hostiles.size() - 1, -1, -1):
		var h: Fighter = _arena.hostiles[i]
		if h.has_meta(&"yard"):
			return h
	var finish: StanceFinish = _cast.stage.pilot.melee.finish
	if finish != null and finish.victim() != null:
		_finished = finish.victim()
	return _finished


## The drawn claw (px): the strike grid's measured claw, else his chest.
static func claw_of(rig: CutRig) -> Vector2:
	if RivetClawSheet.shows(rig.head_card, RivetClawSheet.GRAB):
		return RivetClawSheet.grip(rig.head_card)
	if RivetStrike.shows(rig.head_card):
		return rig.global_position + RivetSwipe.claw_at(rig)
	return rig.global_position + Vector2(0.0, -24.0)


## The drawn body's chest (px): the last living card or the finale's carried drawing.
func body_of(foe: Fighter) -> Vector2:
	var up: Vector2 = Vector2(0.0, -26.0)
	for node: Node in get_tree().root.find_children("*", "StreetFinales", true, false):
		var finales: StreetFinales = node
		for take: StreetFinales.Take in finales._active:
			if take.cue.victim == foe.id and is_instance_valid(take.body):
				var at: Transform2D = take.body._pivot.global_transform
				return at * (take.cue.hold._neck if take.cue.hold != null else up)
	return foe.pos * SimConst.PX_PER_M + up
