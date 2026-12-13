class_name VehicleFuseLook
extends RefCounted
## wk 05 GA-21 (07 VC-04/05 under --car-combat): what a burning, blown and fading car shows. Render
## only, from the cars' own view clocks (VehicleBody.fire_t, wreck_t) and the wreck ledger's alpha.
## - The fuse on an intact card escalates in three stages over fuse_s: smoke with a low lick under
##   the bonnet, a bonnet flame that grows, a pre-blast flare in the last FLARE_S (two pulses a
##   second: inside the three-flashes-a-second budget). Before: the wreck flame at full size from
##   the first tick of the fuse, so an intact burning car never said when it would blow.
## - A blown car leaves glass and parts on the ground round it: flat ink-and-paper shards (no
##   accent), dealt from the car id, fading with the wreck.
## The pitch's own fire sheet draws every stage (features/vehicles/art/<pitch>/fx_fire.png).

const SMOKE_END: float = 0.35  # share of the fuse spent smoking with only a lick
const FLARE_S: float = 0.5
const FLARE_HZ: float = 2.0
const LICK: float = 0.35
const FLAME_FROM: float = 0.5
const FLAME_TO: float = 0.95
const FLARE: float = 1.25
const SHARDS: int = 9
const SHARD_RING_M: Vector2 = Vector2(1.6, 3.2)
const PAPER: Color = Color("#F2E8D5")
const INK: Color = Color("#1B1517")

static var _fuse_s: float = -1.0


static func on() -> bool:
	return ArenaCarCombat.on() or CarsN39.on()  # n39: the city's crash fuse shows the same tell


## The table's fuse in seconds (vehicle_combat.json blast.fuse_s).
static func fuse_s() -> float:
	if _fuse_s < 0.0:
		var r: VehicleCombatRules = VehicleCombatRules.shipped()
		_fuse_s = r.num(r.blast, "fuse_s", 4.0)
	return _fuse_s


## The fuse stage at `t` seconds of `fuse` (0 smoke and lick, 1 bonnet flame, 2 flare) and its size.
static func stage(t: float, fuse: float) -> Vector2:
	var share: float = clampf(t / maxf(fuse, 0.01), 0.0, 1.0)
	if t >= fuse - FLARE_S:
		return Vector2(2.0, FLARE)
	if share < SMOKE_END:
		return Vector2(0.0, LICK)
	var k: float = (share - SMOKE_END) / maxf(1.0 - SMOKE_END - FLARE_S / fuse, 0.01)
	return Vector2(1.0, lerpf(FLAME_FROM, FLAME_TO, clampf(k, 0.0, 1.0)))


## True on the flare's lit half-beats (FLARE_HZ pulses a second).
static func flare_lit(t: float) -> bool:
	return fposmod(t * FLARE_HZ, 1.0) < 0.5


## Draws the fuse stage of burning intact car `b` on `fire` (VehicleFire) at `at` px; false when
## the look is off or `b` is not on a fuse (the caller draws the wreck fire).
static func draw(fire: VehicleFire, b: VehicleBody, at: Vector2, sheet: Texture2D) -> bool:
	if not on() or sheet == null or b.state == VehicleBody.State.WRECK or b.fire_t < 0.0:
		return false
	var t: float = b.fire_t
	var st: Vector2 = stage(t, fuse_s())
	var px: float = SimConst.PX_PER_M
	var c: float = fposmod(t * VehicleFire.SMOKE_HZ + 0.1 * float(b.id % 7), 1.0)
	var up: Vector2 = Vector2(0.15 * sin(c * TAU), -1.0) * (0.4 + c * VehicleFire.SMOKE_RISE_M) * px
	fire.draw_cell(sheet, Vector2i(0, 1), at + up, 0.5 + 0.5 * c, Vector2(0.5, sin(c * PI) * 0.8))
	var frame: int = (int(t * VehicleFire.FPS) + b.id) % 4
	var alpha: float = 0.85 if st.x == 0.0 else 1.0
	if st.x == 2.0 and flare_lit(t):
		fire.draw_cell(
			sheet, Vector2i(frame, 0), at, st.y * 1.2, Vector2(VehicleFire.PITCH_FOOT, 0.6)
		)
	fire.draw_cell(sheet, Vector2i(frame, 0), at, st.y, Vector2(VehicleFire.PITCH_FOOT, alpha))
	return true


## The card tint for `b`: white, or under car combat a wreck's ledger alpha (its ink-out).
static func fade(wrecks: VehicleWrecks, b: VehicleBody) -> Color:
	if wrecks == null or not on() or b.state != VehicleBody.State.WRECK:
		return Color.WHITE
	return Color(1.0, 1.0, 1.0, wrecks.alpha(b.id))


## Under car combat, a VehicleFire for `svc` under the stage's cards `host` (its transform);
## returns the wreck ledger the cards fade by (null: off, nothing added).
static func attach_fire(host: Node2D, svc: VehicleService) -> VehicleWrecks:
	if not on() or svc == null:
		return null
	var fire: VehicleFire = VehicleFire.new()
	fire.service = svc
	fire.z_index = 1
	host.add_child(fire)
	return svc.wrecks


## A blown wreck's shards round its centre `pos` (m), faded by the ledger's `alpha`.
static func debris(ci: CanvasItem, b: VehicleBody, alpha: float) -> void:
	if not on() or b.state != VehicleBody.State.WRECK or alpha <= 0.0:
		return
	var px: float = SimConst.PX_PER_M
	var gk: float = ViewMode.shared().ground_k()
	for k: int in SHARDS:
		var h: int = hash(Vector2i(b.id, k))
		var ang: float = float(h % 3600) / 3600.0 * TAU
		var r: float = lerpf(SHARD_RING_M.x, SHARD_RING_M.y, float((h >> 12) % 1000) / 1000.0)
		var at: Vector2 = (b.pos + Vector2.from_angle(ang) * r * Vector2(1.0, gk)) * px
		var s: float = (0.06 + 0.06 * float((h >> 22) % 4)) * px
		var spin: float = float((h >> 8) % 628) / 100.0
		# drawn round the origin and moved by the transform: a chip this small does not
		# triangulate at city coordinates (n39: the look is on in the city too)
		var pts: PackedVector2Array = shard(Vector2.ZERO, s, spin)
		ci.draw_set_transform(at)
		ci.draw_colored_polygon(pts, Color(PAPER if k % 3 else INK, alpha))
		ci.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(INK, alpha), 1.0)
	ci.draw_set_transform(Vector2.ZERO)


## A three-cornered chip of size `s` px turned `spin` rad at `at`.
static func shard(at: Vector2, s: float, spin: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in [Vector2(1.0, 0.0), Vector2(-0.6, 0.7), Vector2(-0.4, -0.8)]:
		@warning_ignore("return_value_discarded")
		out.append(at + (p * s).rotated(spin))
	return out
