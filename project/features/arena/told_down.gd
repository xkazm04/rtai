class_name ToldDown
extends CanvasLayer
## n45 told-down (`--told-down-n45`): in a boss fight one knows how Rivet stands, and that he fell.
## His health is the city's paper card (HudVitals), at the city's place over the ghost strip and by
## the city's rule: there while he is hurt, gone soon after he is whole. The ink waits until he
## has been seen to fall, and when he is back one line on the city's strip says so (ToldLine).
## Mounted by BossView on a boss's own fight in the arena; a wave's boss and a quest never come
## here. View only.

## The ink's way in at the end of the death beat (s): 0.4 left him 0.6 s of the 1 s he lies.
const FADE_IN_S: float = 0.2

var vitals: HudVitals = HudVitals.new()
var line: ToldLine = ToldLine.new()


## On `host`, for `stage`'s fight with `hook`'s boss; `world` gives sim metres to screen px.
static func mount(host: Node, stage: ArenaStage, hook: BossHook, world: Callable) -> void:
	if not LaunchArgs.on(HudVitals.TOLD) or stage == null or hook.embedded:
		return
	var told: ToldDown = ToldDown.new()
	told.name = &"told_down"
	told.layer = RenderLayers.canvas(&"world_ui")  # under the ink, as in the city
	told.wire(stage, hook, world)
	host.add_child(told)


func wire(stage: ArenaStage, hook: BossHook, world: Callable) -> void:
	stage.death_beat.fade_in_s = FADE_IN_S
	var tick_of: Callable = func() -> int: return stage.tick
	var under: Callable = func(card: Rect2) -> Vector2:
		var to_screen: Transform2D = world.call()
		return under_card(card, hook, to_screen)
	vitals.rivet_of = func() -> Fighter: return stage.arena.rivet
	vitals.enter_city(tick_of, under, PlayerSettings.shared().reduced_motion)
	line.tick_of = tick_of
	line.deaths_of = func() -> int: return stage.deaths
	line.under_of = under
	line.fight = hook.fight
	add_child(vitals)
	add_child(line)


## HudSeeCalm's question for a paper at `card`: how near a body is drawn, and whether it is Rivet's
## or a boss's in his blow (he is drawn far larger than the men the city's own watcher measures).
static func under_card(card: Rect2, hook: BossHook, world: Transform2D) -> Vector2:
	var seen: BossBarClear = BossBarClear.new()  # its boxes only, whatever its own switch says
	seen.hook = hook
	var near: float = BossBarClear.gap(card, seen.bodies(world))
	var state: BossFight.State = hook.fight.state
	var blow: bool = state == BossFight.State.WINDUP or state == BossFight.State.ACTIVE
	return Vector2(near, 1.0 if near < HudSeeCalm.NEAR_PX and blow else 0.0)
