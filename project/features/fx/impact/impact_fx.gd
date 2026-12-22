class_name ImpactFx
extends Node2D
## n39 impact (--impact, --n39): the layer that answers a contact where it happened. Earned ones
## (ClashWatch): a perfect parry or roll, the answer and the counter-strike they open. Plain ones
## (HitSpray): a hit that costs a robot or Rivet hp. A wreck's second after the kill (WreckBeats).
## fx_impact.json says what each gives. Drawn over the fight in the fx view's space; the held
## frame is HeldFrame's. View only: never read by the sim (SimClock.hold is wall time).

## Live bursts at most (a gatling on a crowd of robots).
const KEEP: int = 28
const DRIP_TICKS: int = 7
const NODE: StringName = &"ImpactFx"
const CAM_KEY: StringName = &"impact_feel_cam"

var arena: CombatArena
var table: ImpactTable
var watch: ClashWatch
var spray: HitSpray
var wrecks: WreckBeats
## The canvas's px per metre.
var px: float = 48.0
var bursts: Array[ClashBurst] = []
## The plating on the ground: its own item under the bodies, redrawn only while a chip moves.
var ground: Node2D = Node2D.new()
## Evidence: contacts answered since the mount, by kind.
var answered: Dictionary[StringName, int] = {}
## The held frame's one owner (two contacts landing together, the street's budget).
var frame: HeldFrame = HeldFrame.new()
var sound: ImpactSound = ImpactSound.new()
var meter: ImpactMeter = ImpactMeter.new()
var _was_live: bool = false
var _chips_dirty: bool = false
var _drip_tick: int = -1


## Called every frame by the fx view's own draw (TypeSparks.draw): mounts the layer under `host`
## once per arena. Nothing with the flag off.
static func ensure(host: CanvasItem, p_arena: CombatArena, p_px: float) -> void:
	if not ImpactFlag.on() or p_arena == null or host == null:
		return
	var old: ImpactFx = host.get_node_or_null(NodePath(NODE)) as ImpactFx
	if old != null and old.arena == p_arena:
		return
	if old != null:
		old.name = &"ImpactFxOld"
		old.queue_free()
	@warning_ignore("return_value_discarded")
	attach(host, p_arena, p_px)


## The view's FeelCam for this arena (MeleeFeel.attach offers it): the layer asks it for the kick,
## the shake and the held frame when a contact lands.
static func offer_cam(p_arena: CombatArena, p_cam: FeelCam) -> void:
	if p_arena != null and ImpactFlag.on():
		p_arena.set_meta(CAM_KEY, p_cam)


## Adds the layer under `host` (the fx view); null with the flag off.
static func attach(host: Node, p_arena: CombatArena, p_px: float) -> ImpactFx:
	if not ImpactFlag.on() or p_arena == null or host == null:
		return null
	var fx: ImpactFx = ImpactFx.new()
	fx.name = NODE
	fx.arena = p_arena
	fx.px = p_px
	fx.table = ImpactTable.shipped()
	fx.watch = ClashWatch.new(p_arena)
	fx.use_parent_material = true
	@warning_ignore("return_value_discarded")
	fx.watch.clashed.connect(fx._on_clashed)
	fx.spray = HitSpray.attach(p_arena, fx.table)
	@warning_ignore("return_value_discarded")
	fx.spray.sprayed.connect(fx._on_sprayed)
	fx.wrecks = WreckBeats.attach(p_arena, WreckTable.shipped())
	@warning_ignore("return_value_discarded")
	fx.wrecks.beat.connect(fx._on_wreck)
	fx.ground.use_parent_material = true
	ClashArt.under_bodies(fx.ground)
	@warning_ignore("return_value_discarded")
	fx.ground.draw.connect(fx._draw_ground)
	fx.add_child(fx.ground)
	host.add_child(fx)
	return fx


func _exit_tree() -> void:
	meter.report(self)


func cam() -> FeelCam:
	if not arena.has_meta(CAM_KEY):
		return null
	var c: FeelCam = arena.get_meta(CAM_KEY)
	return c


func _process(_delta: float) -> void:
	meter.frame()
	LiveInput.latch_latest()  # a tap made inside a held frame reaches the sim when it ends
	watch.bind()
	spray.body.find(get_parent())
	var now: int = arena.tick
	_drip(now)
	wrecks.step(now)
	sound.step(arena)
	var live: bool = false
	var chips: bool = false
	for b: ClashBurst in bursts:
		live = live or b.moving(now - b.tick)
		chips = chips or b.chips_moving(now - b.tick, ClashArt.FADE_TICKS)
	if live or _was_live:
		queue_redraw()
	if chips or _chips_dirty:
		ground.queue_redraw()
	_was_live = live
	_chips_dirty = false
	meter.close()


func _draw() -> void:
	meter.open()
	var now: int = arena.tick
	for i: int in range(bursts.size() - 1, -1, -1):
		if bursts[i].done(now - bursts[i].tick):
			bursts.remove_at(i)
			_chips_dirty = true
	for b: ClashBurst in HoldMarks.front(arena, bursts):  # n43 claw: not over a held man
		spray.seat(b, now - b.tick)
		ClashArt.draw(self, b, px, now)
	meter.close()


func _draw_ground() -> void:
	meter.open()
	for b: ClashBurst in bursts:
		ClashArt.chips(ground, b, px, arena.tick - b.tick)
	meter.close()


## One contact of `kind` at `at` (m) along `dir`: the burst, the camera, the sound. `away` (unit,
## or zero) is the way from the attacker through the struck body: the row's far_m moves the
## contact that far, to the body's far side.
func land(kind: StringName, at: Vector2, dir: Vector2, away: Vector2 = Vector2.ZERO) -> void:
	@warning_ignore("return_value_discarded")
	place(kind, at, dir, away)


## land(), handing back the burst (null when the row is unknown or the frame has a heavier owner).
func place(kind: StringName, at: Vector2, dir: Vector2, away: Vector2) -> ClashBurst:
	var row: ImpactTable.Row = table.rows.get(kind)
	if row == null or not frame.owns(row, arena.tick, bursts):
		return null
	answered[kind] = answered.get(kind, 0) + 1
	var far: Vector2 = away * row.far_m
	bursts.append(ImpactN40.over(bursts, ClashBurst.make(row, at + far, dir, arena.tick)))
	bursts[-1].shift = far
	frame.take(bursts[-1], arena.tick)
	_chips_dirty = ClashBurst.trim(bursts, KEEP, table.chip_cap) or _chips_dirty
	@warning_ignore("return_value_discarded")
	frame.feel(cam(), row, dir, arena.tick)
	@warning_ignore("return_value_discarded")
	sound.play(arena, row, at)
	_chips_dirty = true
	queue_redraw()
	return bursts[-1]


## While a perfect answer's opening lasts the opened foe shorts out: a few sparks off his chest
## every DRIP_TICKS, so the reward is read on the body (hit him now), not only on the icon.
func _drip(now: int) -> void:
	if now == _drip_tick or now % DRIP_TICKS != 0:
		return
	_drip_tick = now
	var foe: Fighter = watch.open_foe()
	if foe != null and HitSpray.robot(foe):  # a human held open does not spark
		land(ClashWatch.OPENING, ClashKind.chest(foe), Vector2.UP.rotated(sin(now * 1.7) * 0.6))


## An earned contact (ClashWatch): its direction is the way from Rivet through it. A parry's
## flare goes to the edge of his card toward the attacker; its ring stays at his guard.
func _on_clashed(kind: StringName, at: Vector2, dir: Vector2) -> void:
	var b: ClashBurst = place(watch.sized(kind), at, dir, dir)
	if b != null and RivetCard.at_guard(kind):
		b.at = RivetCard.guard_edge(arena.rivet, dir, ClashKind.boss_of(arena) != null)


## A wreck's beat lands unless it would be drawn on Rivet's card (he is standing on the wreck).
func _on_wreck(kind: StringName, at: Vector2, dir: Vector2) -> void:
	var row: ImpactTable.Row = table.rows.get(kind)
	if row != null and not RivetCard.on_rivet(arena.rivet, at - Vector2(0.0, row.lift_m)):
		land(kind, at, dir)


func _on_sprayed(kind: StringName, at: Vector2, dir: Vector2) -> void:
	if watch.answers(spray.struck):  # the first hit in the window a perfect answer earned
		kind = ClashWatch.ANSWER
		at = ClashKind.chest(spray.struck)  # a big boss's chest, not his feet
	var b: ClashBurst = place(kind, at, dir, spray.away)
	if b != null:
		b.follow = spray.struck
