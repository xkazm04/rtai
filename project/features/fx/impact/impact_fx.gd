class_name ImpactFx
extends Node2D
## n39 impact (--impact, --n39): the layer that answers a contact where it happened. Earned ones:
## a perfect parry, a perfect roll, the counter-strike they open (ClashWatch names them). Plain
## ones: a hit that costs a robot or Rivet hp (HitSpray). fx_impact.json says what each gives.
## Drawn over the fight in the fx view's space; the camera's kick, shake and held frame go through
## FeelCam. View only: made by the view, never read by the sim, and a held frame is SimClock.hold
## (wall time; every tick is unchanged).

## Live bursts at most (a gatling on a crowd of robots).
const KEEP: int = 28

const SEAT_TICKS: int = 2
const DRIP_TICKS: int = 7
const NODE: StringName = &"ImpactFx"
const CAM_KEY: StringName = &"impact_feel_cam"

var arena: CombatArena
var table: ImpactTable
var watch: ClashWatch
var spray: HitSpray
## The canvas's px per metre.
var px: float = 48.0
var bursts: Array[ClashBurst] = []
## The plating on the ground: its own canvas item, drawn under the live marks and redrawn only
## while a chip flies or fades (resting chips cost nothing a frame).
var ground: Node2D = Node2D.new()
## Evidence: contacts answered since the mount, by kind.
var answered: Dictionary[StringName, int] = {}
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
	fx.watch.clashed.connect(fx.land)
	fx.spray = HitSpray.attach(p_arena, fx.table)
	@warning_ignore("return_value_discarded")
	fx.spray.sprayed.connect(fx._on_sprayed)
	fx.ground.use_parent_material = true
	fx.ground.show_behind_parent = true
	@warning_ignore("return_value_discarded")
	fx.ground.draw.connect(fx._draw_ground)
	fx.add_child(fx.ground)
	host.add_child(fx)
	return fx


func cam() -> FeelCam:
	if not arena.has_meta(CAM_KEY):
		return null
	var c: FeelCam = arena.get_meta(CAM_KEY)
	return c


func _process(_delta: float) -> void:
	LiveInput.latch_latest()  # a tap made inside a held frame reaches the sim when it ends
	watch.bind()
	spray.body.find(get_parent())
	var now: int = arena.tick
	_drip(now)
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


func _draw() -> void:
	var now: int = arena.tick
	for i: int in range(bursts.size() - 1, -1, -1):
		if bursts[i].done(now - bursts[i].tick):
			bursts.remove_at(i)
			_chips_dirty = true
	for b: ClashBurst in bursts:
		_seat(b, now - b.tick)
		ClashArt.draw(self, b, px, now)


func _draw_ground() -> void:
	for b: ClashBurst in bursts:
		ClashArt.chips(ground, b, px, arena.tick - b.tick)


## One contact of `kind` at `at` (m) along `dir`: the burst, the camera, the sound.
func land(kind: StringName, at: Vector2, dir: Vector2) -> void:
	var row: ImpactTable.Row = table.rows.get(kind)
	if row == null:
		return
	answered[kind] = answered.get(kind, 0) + 1
	bursts.append(ClashBurst.make(row, at, dir, arena.tick))
	_trim()
	_feel(row, dir)
	@warning_ignore("return_value_discarded")
	ImpactSound.play(arena, row.cues, at)
	_chips_dirty = true
	queue_redraw()


## While a perfect answer's opening lasts the opened foe shorts out: a few sparks off his chest
## every DRIP_TICKS, so the reward is read on the body (hit him now), not only on the icon.
func _drip(now: int) -> void:
	if now == _drip_tick or now % DRIP_TICKS != 0:
		return
	_drip_tick = now
	var foe: Fighter = watch.open_foe()
	if foe != null:
		land(ClashWatch.OPENING, ClashWatch.chest(foe), Vector2.UP.rotated(sin(now * 1.7) * 0.6))


func _on_sprayed(kind: StringName, at: Vector2, dir: Vector2) -> void:
	var before: int = answered.get(kind, 0)
	land(kind, at, dir)
	if answered.get(kind, 0) > before and not bursts.is_empty():
		bursts[-1].follow = spray.struck


## A live contact can shove the chassis before its next draw (TypeSparks.follow_plate): for its
## first SEAT_TICKS a spray sits on the plate of the card on screen, then its sparks leave it.
func _seat(b: ClashBurst, age: int) -> void:
	if b.follow == null or age > SEAT_TICKS:
		b.follow = null
		return
	var plate: Vector3 = spray.body.plate(b.follow)
	if plate.z > 0.0:
		b.seat(Vector2(plate.x, plate.y))


## Chips on the ground past the table's cap, or more bursts than KEEP: the oldest go first.
func _trim() -> void:
	while bursts.size() > KEEP:
		bursts.remove_at(0)
	var chips: int = 0
	for i: int in range(bursts.size() - 1, -1, -1):
		chips += bursts[i].row.chips
		if chips > table.chip_cap and bursts[i].row.chips > 0 and i < bursts.size() - 1:
			bursts.remove_at(i)
			_chips_dirty = true


## The camera's answer: the row's hit_feel class (kick, shake, stop), then the held frame topped
## up to stop_ticks whatever the stop cooldown and the per-second cap said: an earned beat is rare
## by design and its reward must be felt. SimClock.hold keeps the longer hold: it never adds up.
func _feel(row: ImpactTable.Row, dir: Vector2) -> void:
	var c: FeelCam = cam()
	if c == null or row.feel_class == &"":
		return
	@warning_ignore("return_value_discarded")
	c.hit(&"", row.feel_class, dir, false, arena.tick)
	if c.feel.enabled and not c.reduced_motion and c.clock != null and row.stop_ticks > 0:
		c.clock.hold(row.stop_ticks * SimClock.TICK_DT)
