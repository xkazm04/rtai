class_name ServoWings
extends RefCounted
## Servo's rack wings and their bays on the rig's canvas (n37: split out of ServoRig, which stood
## at its line stop). Each wing is rack3.png (three bays deep) or the 2-row wing with its back row
## repeated; an empty bay goes dark, a full one holds its docked drone; phase 3 loses a wing.
## Render only.

## n39 (--boss-poses): a perfect parry slaps both wings back this far (radians at the parry,
## easing home with BossHurt.parry_k).
const PARRY_FLOP: float = 0.8

var px: float = 32.0
var rack: ServoRack = null
var parts: ServoParts = null
var fight: BossFight = null
## The duel's stance (null with --stance off): its last perfect parry shows on the wings.
var stance: BossStance = null
## The body's scale and tint this draw.
var k: float = 1.0
var tint: Color = Color.WHITE
var _bays: ServoBays = ServoBays.new()
var _pal: PaletteTokens = PaletteTokens.shared()


## Both wings and their bays for a body at `o` (metres). `down`: the defeat (ServoFall spills
## the docked drones itself).
func draw(c: CanvasItem, o: Vector2, fwd: Vector2) -> void:
	var f: BossFight = fight
	var side: Vector2 = fwd.orthogonal()
	var rot: float = fwd.angle() - PI / 2
	var wing: Texture2D = parts.tex[&"rack"]
	for s: float in [-1.0, 1.0]:
		if s > 0.0 and rack.count(ServoRack.Cell.BROKEN) > 0:
			continue  # phase 3: the wing of ServoRack.break_wing (its across < 0 is our side +1)
		var at: Vector2 = o + side * s * (1.305 + rack.spine_m() * 0.5) - fwd * 0.765
		at += ServoShift.shake(f) if s > 0.0 else Vector2.ZERO
		var flip: float = -1.0 if s > 0.0 else 1.0
		var turn: float = _turn(fwd, s)  # n39: a blow sweeps the wing about its root
		at = _root(o, fwd, s) + (at - _root(o, fwd, s)).rotated(turn)
		var scale: Vector2 = Vector2(flip, 1.0) * k * px / ServoRig.ART_PPM
		c.draw_set_transform(at * px, rot + turn, scale)
		_wing_art(c, wing)
		ServoWingBand.draw(c, wing.get_height() * 0.5, wing.get_width() * 0.5, tint)
	c.draw_set_transform(Vector2.ZERO)
	_bay_cells(c, _swept(points(o, fwd), o, fwd), rot)


## The wing's root on side `s`: where it meets the spine (its sweep's pivot).
func _root(o: Vector2, fwd: Vector2, s: float) -> Vector2:
	return o + fwd.orthogonal() * s * rack.spine_m() * 0.5 - fwd * 0.765


## The canvas angle a wing on side `s` turns by now (ServoStrike.sweep: + is swept back).
func _turn(fwd: Vector2, s: float) -> float:
	var out: Vector2 = fwd.orthogonal() * s
	var back: float = ServoStrike.sweep(fight, s) + ServoRecoil.wings(fight, stance, PARRY_FLOP)
	return back * signf(out.cross(-fwd))


## The bays ride their wing's sweep.
func _swept(pts: Array[Vector2], o: Vector2, fwd: Vector2) -> Array[Vector2]:
	if _turn(fwd, -1.0) == 0.0 and _turn(fwd, 1.0) == 0.0:
		return pts
	var out: Array[Vector2] = []
	for p: Vector2 in pts:
		var s: float = 1.0 if (p - o).dot(fwd.orthogonal()) > 0.0 else -1.0
		out.append(_root(o, fwd, s) + (p - _root(o, fwd, s)).rotated(_turn(fwd, s)))
	return out


## Where each cell's bay is drawn: on the rack art's bays (ServoBays), else the sim's cells.
func points(o: Vector2, fwd: Vector2) -> Array[Vector2]:
	_bays.rack = rack
	_bays.px = px
	_bays.wing_c_m = 1.305 + rack.spine_m() * 0.5
	return _bays.points(o, fwd, k, ServoShift.shake(fight), ServoRig.DOCKED_ON_BAYS)


## Each rack cell: an empty bay goes dark, a full one holds its docked drone.
func _bay_cells(c: CanvasItem, pts: Array[Vector2], rot: float) -> void:
	var bay: Color = Color(_pal.color(&"ink"), 0.85)
	var on: bool = ServoRig.DOCKED_ON_BAYS and _bays.on_art()
	var down: bool = fight.state == BossFight.State.DEFEATED
	for i: int in rack.state.size():
		var st: int = rack.state[i]
		var at: Vector2 = pts[i]
		if st == ServoRack.Cell.OUT or st == ServoRack.Cell.REFILL:
			c.draw_circle(at * px, 0.3 * px, bay)
		elif st != ServoRack.Cell.FULL or ServoRig.DOCKED_M <= 0.0 or down:  # ServoFall.spill
			continue
		elif on:
			_bays.docked(c, at * px, rot, k, tint)
		else:
			_docked(c, at, rot)


## Three rows: rack3.png (tools/art/servo_rack3.py, one frame 3 bays deep) with its bottom on
## the 2-row wing's; other row counts keep the repeated back row (_extra_rows).
func _wing_art(c: CanvasItem, wing: Texture2D) -> void:
	var sz: Vector2 = wing.get_size()
	if rack.rows() == 3:
		var deep: Texture2D = parts.tex[&"rack3"]
		c.draw_texture(deep, Vector2(-sz.x * 0.5, sz.y * 0.5 - deep.get_height()), tint)
		return
	c.draw_texture(wing, -sz * 0.5, tint)
	_extra_rows(c, wing)


## The wing art is two bay rows deep (its +y faces forward); each further rack row repeats its
## back row (the texture's top half) one row further back, so the bays sit on rack.cell_pos.
func _extra_rows(c: CanvasItem, wing: Texture2D) -> void:
	var sz: Vector2 = wing.get_size()
	var row_px: float = sz.y * 0.5
	for r: int in range(2, rack.rows()):
		var dst: Rect2 = Rect2(-sz.x * 0.5, -sz.y * 0.5 - row_px * (r - 1), sz.x, row_px)
		c.draw_texture_rect_region(wing, dst, Rect2(0.0, 0.0, sz.x, row_px), tint)


func _docked(c: CanvasItem, at: Vector2, rot: float) -> void:
	var h: float = ServoRig.DOCKED_M * 0.5 * k * px
	c.draw_set_transform(at * px, rot)
	c.draw_rect(Rect2(-h - 1.5, -h - 1.5, h * 2.0 + 3.0, h * 2.0 + 3.0), _pal.color(&"ink") * tint)
	c.draw_rect(Rect2(-h, -h, h * 2.0, h * 2.0), _pal.color(&"paper_2") * tint)
	c.draw_set_transform(Vector2.ZERO)
