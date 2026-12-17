class_name CloudDispatch03
extends RefCounted
## One radio line per completed mechanism. Keep it through the recovery and
## briefly through a following choice, never over a conflicting command hint.
const RESCUED: Array[StringName] = [
	&"CLOUD__SHOUT_RIVET", &"CLOUD__SHOUT_HALO", &"CLOUD__SHOUT_TORQUE"
]
const REWARD: Array[StringName] = [&"CLOUD__STALL", &"CLOUD__RECHARGE", &"CLOUD__BOOST"]
var _message: String
var _until: int
var _tone: Color


func record(d: CloudBattle03) -> void:
	if d.stage != d.Stage.CAST or d.age != d.contact or d.actor == d.FOE:
		return
	_tone = CloudInk03.MINT
	if d.kind == d.Action.LINK and not d.salvage.ruined():
		if d.tuned[d.actor] == 3:
			_message = Loc.t(RESCUED[d.actor])
		else:
			_message = tr(&"CLOUD__RELAY").format({"n": d.tuned[d.actor]})
	elif d.kind == d.Action.SCRAP:
		_tone = CloudInk03.ROSE
		_message = (
			Loc.t(&"CLOUD__SHOUT_CUT") if d.salvage.taken.count(-1) == 2 else tr(REWARD[d.actor])
		)
	else:
		return
	_until = d.tick + 88


func radio(d: CloudBattle03, p: CloudInk03) -> void:
	var message := _message
	var tone := _tone
	if d.tick >= _until:
		if d.stage != d.Stage.CHOOSE or (d.turns > 3 and d.age <= 128 and not d.salvage.ruined()):
			return
		var lost: bool = d.salvage.ruined()
		message = tr(&"CLOUD__SCAR" if lost else &"CLOUD__GOAL")
		tone = p.ROSE if lost else p.PAPER
	var x: float = 26.
	if d.stage == d.Stage.CAST and d.actor == 1:
		x = 403.
	p.film.glaze(Rect2(x, 79, 343, 34), Color(p.BLUE, .977), Color(p.INK, .937))
	p.slab(Rect2(x, 79, 19, 34), tone)
	p.text(message, Vector2(x + 19, 102), 304, 16, tone)


func ending(d: CloudBattle03, p: CloudInk03, size: Vector2) -> void:
	if d.age < 35:
		return
	var title: StringName = &"CLOUD__TUNED" if d.healed else &"CLOUD__WON"
	if d.finisher == &"loss":
		title = &"CLOUD__LOST"
	var x := size.x * .5
	var y := size.y * .805
	var tint: Color = p.CYAN if d.healed else p.GOLD
	if d.finisher == &"loss":
		tint = p.ROSE
	if d.finisher == &"win":
		var fate: String = tr(&"CLOUD__INTACT") if d.healed else Loc.t(&"CLOUD__BROKEN")
		p.slab(Rect2(x - 159, y - 30, 352, 32), p.INK)
		p.text(fate, Vector2(x - 148, y - 8), 329, 16, tint)
	p.plate(Rect2(x - 236, y, 472, 72), p.NAVY, tint)
	p.text(tr(title), Vector2(x - 208, y + 48), 416, 30)
	var recap: StringName = &"CLOUD__HARD_RECAP" if d.flight.active else &"CLOUD__RECAP"
	var line: String = tr(recap).format({"turns": d.turns, "boosts": d.on_time})
	p.slab(Rect2(x - 184, y + 70, 331, 33), Color(p.INK, .93))
	p.text(line, Vector2(x - 177, y + 93), 317, 17, tint)
