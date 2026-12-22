class_name RoamNotice
extends Node
## Night n40 roam (view only): a lost fight is said. When Rivet goes down in the street he wakes at
## his free-roam start with the heat cleared (RoamStage); without a word the jump read as a glitch.
## The view's notice line (quest 1's SaveNotice under the HUD) says what happened.

const KEY: StringName = &"ROAM__WOKE"
const CAR_KEY: StringName = &"ROAM__WOKE_CAR"

var stage: RoamStage = null
var notice: SaveNotice = null
var _deaths: int = 0


static func attach(parent: Node, p_stage: RoamStage, p_notice: SaveNotice) -> RoamNotice:
	var n: RoamNotice = RoamNotice.new()
	n.stage = p_stage
	n.notice = p_notice
	n._deaths = p_stage.deaths
	parent.add_child(n)
	return n


func _process(_delta: float) -> void:
	if stage == null or notice == null or stage.deaths == _deaths:
		return
	_deaths = stage.deaths
	notice.show(Loc.t(CAR_KEY if CarKnock.ran_down(stage.arena.rivet) else KEY))
