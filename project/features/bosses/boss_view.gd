class_name BossView
extends Node2D
## A boss's body on screen. The base draws a plain ink disc with a facing tick (a boss with no
## art yet); a boss's own look lives in `features/bosses/<id>/<id>_body_view.gd` (extends
## BossView, found by that path), drawn in the print with the cast. attach() lays the three boss
## views on the arena's CollectCallView: the telegraph under the actors, the body with them,
## the bar on the HUD layer. Render only (SIM-03): every view reads the fight each frame.

## The view scale, for a boss script that must not name the boot class Ink (layers ratchet).
const INK_PX_PER_M: float = Ink.PX_PER_M
const INK_INK: Color = Ink.INK
const INK_CREAM: Color = Ink.CREAM
const INK_VERMILION: Color = Ink.VERMILION

var fight: BossFight = null
var adds: BossAdds = null
## The view's blood: the boss and its adds are robots (they leak oil, never red).
var blood: CombatBlood = null
## Null with --stance off.
var stance: BossStance = null
## The fight's arena (a boss's view may listen to its kill_landed: render only, never steps it).
var arena: CombatArena = null


static func attach(view: Node, hook: BossHook, p_arena: CombatArena = null) -> void:
	var v: CollectCallView = view as CollectCallView
	if v == null:
		return
	var tell: BossTellView = BossTellView.new()
	tell.fight = hook.fight
	tell.adds = hook.adds
	tell.duel = hook.stance != null
	var body: BossView = make(hook.fight.spec.id)
	body.fight = hook.fight
	body.adds = hook.adds
	body.blood = v.blood
	body.arena = p_arena
	body.stance = hook.stance
	if hook.fight.track != null:
		body.add_child(BossTrackGlint.of(hook.fight))
	if hook.stance != null:
		body.add_child(BossParryFlash.of(hook.stance, hook.fight, Ink.PX_PER_M))
	BossDressing.attach(v.stage_view, String(hook.fight.spec.arena.id), hook.origin)  # n8 city
	if v.print_stage != null:  # on the actors' layer like the cast rigs: true colours, no ink snap
		tell.z_index = RenderLayers.z(&"actors") - 1 + RigDepthSort.ground_dz()
		tell.scale = v.cast_view.scale
		v.print_stage.actor_layer().add_child(tell)
		body.z_index = RenderLayers.z(&"actors")
		body.scale = v.cast_view.scale
		v.print_stage.actor_layer().add_child(body)
	else:
		v.add_child(tell)
		v.add_child(body)
	if hook.stance != null:
		BossDefenceView.mount(body, func() -> FeelCam: return v.feel_cam)
	BossBraceSkin.mount(body)  # n40 bossart: the brace on his body (flagged inside)
	_attach_bars(v, hook)
	@warning_ignore("return_value_discarded")
	BossMusic.attach(v, hook.fight)
	if BossCam.wanted():
		var cam: BossCam = BossCam.new()
		cam.view = v
		cam.hook = hook
		v.add_child(cam)


static func _attach_bars(v: CollectCallView, hook: BossHook) -> void:
	# n43 light: the room's own light per phase (--light-n43)
	BossRoom.mount(v.stage_view, v.print_stage, v.stage_view.stage as ArenaStage, hook)
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = RenderLayers.canvas(&"hud")
	v.add_child(layer)
	var bar: BossBar = BossBar.new()
	bar.fight = hook.fight
	bar.crest = PortraitBook.new().face(String(hook.fight.spec.id))
	bar.clear = BossBarClear.of(hook)  # n45: the paper gives way to who stands under it
	bar.world = func() -> Transform2D: return _world_px(v)
	layer.add_child(bar)
	if hook.stance != null and hook.stance.breakable():
		bar.deeper = BossStanceBar.HEIGHT + BossStanceBar.GAP
		bar.add_child(BossStanceBar.of(hook.stance, hook.fight))
	if v.city_view == null:  # n45: the souls' panel gives way too (flagged inside)
		BossSoulsClear.mount(layer, hook, bar.world)
	BossRecallView.mount(bar)  # n43: what he says to a Rivet who comes back (flagged inside)
	ToldDown.mount(v, v.stage_view.stage as ArenaStage, hook, bar.world)  # n45 (flagged inside)


## Sim metres to screen px where the cast is drawn.
static func _world_px(v: CollectCallView) -> Transform2D:
	return v.cast_view.get_global_transform_with_canvas().scaled_local(Vector2.ONE * Ink.PX_PER_M)


## The boss's own body view, or the base disc.
static func make(boss_id: StringName) -> BossView:
	var path: String = "res://features/bosses/%s/%s_body_view.gd" % [boss_id, boss_id]
	if ResourceLoader.exists(path):
		var scr: GDScript = load(path) as GDScript
		var obj: Variant = scr.new() if scr != null and scr.can_instantiate() else null
		if obj is BossView:
			return obj
		Log.warn("bosses", "%s does not extend BossView" % path)
	return BossView.new()


func _process(_delta: float) -> void:
	if blood != null and fight != null:
		blood.victims.robot_ids[fight.body.id] = true
		for f: BossFight in adds.fights if adds != null else []:
			blood.victims.robot_ids[f.body.id] = true
	queue_redraw()


func _draw() -> void:
	if fight == null:
		return
	var at: Vector2 = Ink.px(fight.body.pos)
	var r: float = fight.body.radius_m * Ink.PX_PER_M
	draw_circle(at, r, Ink.INK)
	draw_line(at, at + fight.body.facing * r * 1.3, Ink.CREAM, 4.0)
	for f: BossFight in standing_adds():
		draw_circle(Ink.px(f.body.pos), f.body.radius_m * Ink.PX_PER_M, Ink.INK)


## The adds still up (a downed add leaves the floor in this first pass).
func standing_adds() -> Array[BossFight]:
	var out: Array[BossFight] = []
	if adds != null:
		for f: BossFight in adds.fights:
			if f.state != BossFight.State.DEFEATED:
				out.append(f)
	return out


## Metres to the view's pixels (Ink.px), for the same reason.
static func ink_px(m: Vector2) -> Vector2:
	return Ink.px(m)
