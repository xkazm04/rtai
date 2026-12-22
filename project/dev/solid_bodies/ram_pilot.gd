extends InputSource
## n44 solid, --solid-ram=on: the wave bot's hands on a player who only wants the tackle. He sprints
## at the nearest man on his feet, always; with none standing, or only robots, the bot plays.

var _inner: InputSource
var _stage: ArenaStage


func _init(inner: InputSource, stage: ArenaStage) -> void:
	_inner = inner
	_stage = stage


func sample(tick: int) -> TickInput:
	var t: TickInput = _inner.sample(tick)
	var at: Vector2 = _stage.arena.rivet.pos
	var man: Fighter = null
	for h: Fighter in _stage.arena.hostiles:
		if not h.alive() or h.machine or not SolidBodies.covers(h):
			continue
		var areas: FightAreas = _stage.arena.areas
		var fx: FighterFx = areas.effect(h) if areas != null else null
		if fx != null and fx.down_ticks > 0:
			continue
		if man == null or at.distance_to(h.pos) < at.distance_to(man.pos):
			man = h
	if man == null:
		return t
	var go: Vector2 = at.direction_to(man.pos) * TickInput.AXIS_MAX
	var held: int = t.buttons | (1 << _stage.pilot.actions.bit(&"sprint"))
	return TickInput.new(held, roundi(go.x), roundi(go.y))
