# gdlint: disable=max-public-methods
@abstract class_name CitySimBackend
extends RefCounted
## The bubble sim's one interface, met by the native CitySim (CitySimNative wraps the
## GDExtension class) and by the permanent GDScript reference (CitySimRef, NAT-06). The API is
## coarse (NAT-02): one step() and one write_render() per frame; spawn, kill and the chunk stamps
## are the documented rare calls. All sim maths is doubles with + - * / sqrt floor (NAT-07).

@abstract func backend_name() -> StringName
@abstract func init(seed_value: int) -> void
@abstract func set_radii(ra: float, rb: float, riot: float) -> void
@abstract func stamp_chunk(cx: int, cy: int, tiles: PackedByteArray, cells: PackedByteArray) -> void
@abstract func clear_chunk(cx: int, cy: int) -> void
@abstract func cell_at(x: float, y: float) -> int
@abstract func tile_at(x: float, y: float) -> int
## spec: SimConst.SP_LEN floats laid out SP_KIND..SP_DIR. Returns the slot, or -1 when full.
@abstract func spawn(spec: PackedFloat64Array) -> int
@abstract func set_riot_centre(i: int, x: float, y: float) -> void
@abstract func kill(i: int) -> void
## A car hit person i at (vx, vy) m/s (the vehicles feature): lethal = dead, else a knockdown.
@abstract func strike(i: int, vx: float, vy: float, lethal: bool) -> void
## A bang at (x, y) from outside the sim (the arena's gunfire on the city block): walking
## pedestrians within 9 m flee from it. A sim write (one rnd() per ped): call it from the tick.
@abstract func scare(x: float, y: float) -> void
## Render only: a car slot's state for the atlas pick (custom.y; VehicleBody.State).
@abstract func set_car_state(i: int, state: int) -> void
## Sim input: points outside the sim (service cars' hull circles, x y pairs, at most
## SimConst.OBST_MAX) that traffic brakes for like a car ahead; kept until the next call.
@abstract func set_obstacles(xy: PackedFloat64Array) -> void
## n18 police: the wanted level (0-3; -1 = pre-n18 police, the default) and the point a cop last
## saw Rivet. A sim input set before step() and kept until the next call.
@abstract func set_heat(level: int, x: float, y: float) -> void
## n45 tidy traffic: 1 = cars keep a gap in every tier and enter a junction only with room behind it
## (CitySimCarTidy, CitySimCarCross), 0 = before. init() sets 0: call it after.
@abstract func set_traffic(mode: int) -> void
## n45 free spot: 1 = a stuck car leaves only out of the picture and a police car's crew gets out at
## its doors, one after the other (CitySimCarCrew), 0 = before. init() sets 0: call it after.
@abstract func set_free_spot(mode: int) -> void
## n45 swing back: 1 = a tidy car on its way back into its lane rolls on past one that waits for it
## (CitySimCarBack), 0 = before. init() sets 0: call it after.
@abstract func set_swing_back(mode: int) -> void
## n45 city spell: 1 = people who walk at each other step aside (CitySimPeopleAside), 0 = before.
## init() sets 0: call it after.
@abstract func set_city_spell(mode: int) -> void

## n45 in picture: the ground the player sees, from the step's target (m); an engaged cop begins to
## fire only from inside it. A sim input kept until the next call; x1 <= x0 = no such rule (init's).
@abstract func set_shown(x0: float, y0: float, x1: float, y1: float) -> void
## Officer i, just spawned in a car, walks to (x, y) before anything else (M_OUT); `late` s of his
## first round's delay are already over.
@abstract func get_out(i: int, x: float, y: float, late: float) -> void
## The level set_heat() last stored (clamped to -1..3).
@abstract func heat_level() -> int
## n18 police: the heat ladder's tune (SimConst.PT_LEN floats, PT_FOOT0..PT_WALK_V; the heat
## table's `city` block); a sim input kept across init().
@abstract func set_police(tune: PackedFloat64Array) -> void
## One fixed tick (SIM-01): dt is SimClock.TICK_DT; cam is the bubble centre; tg the pursuit target.
@abstract func step(dt: float, camx: float, camy: float, tgx: float, tgy: float) -> void
@abstract func get_counters() -> PackedInt32Array
## Every live actor (SNAP_STRIDE floats) then every live projectile, in slot order: the parity
## and replay state (SIM-05).
@abstract func snapshot() -> PackedFloat64Array
## The player body for the next step (SimConst.BD_LEN floats, BD_X..BD_FLEE; features/bodies).
@abstract func set_body(spec: PackedFloat64Array) -> void
## After a step: BR_X, BR_Y (the body pushed out of people), BR_N, then (slot, x, y) knockdowns.
@abstract func body_result() -> PackedFloat64Array
## With a contact mesh, hips gives the standing ped and cop scales in px. Zero uses the round blob.
@abstract
func set_render(mms: Array[RID], clips: PackedInt32Array, hips: Vector2 = Vector2.ZERO) -> void
@abstract func write_render(vx0: float, vy0: float, vx1: float, vy1: float) -> void
@abstract func get_render_counts() -> PackedInt32Array
## Render only (never sim state): slots drawn by a full cutout rig skip their atlas body.
@abstract func set_rig_slots(slots: PackedInt32Array) -> void
## Render only: the person quad's size in world px (the baked crowd atlas cell).
@abstract func set_person_px(px: float) -> void
## Render only: the art variant (crowd look) of every slot.
@abstract func get_variants() -> PackedByteArray
## Police flow field (WLD-09): SimConst.FS_LEN ints (computes, cells reached, last/max us).
@abstract func flow_stats() -> PackedInt32Array
## Flow-field distance in cells from (x, y) to the pursuit target, or -1.
@abstract func flow_dist(x: float, y: float) -> int
## Line of sight on the 1 m cell map: every cell strictly between the two points' cells walkable.
@abstract func sight(x0: float, y0: float, x1: float, y1: float) -> bool

## A live foot cop within r of (x, y) with sight to it (no snapshot copy; n18 police item 7).
@abstract func cop_sees(x: float, y: float, r: float) -> bool
