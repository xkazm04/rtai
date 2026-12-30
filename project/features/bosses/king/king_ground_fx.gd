class_name KingGroundFx
extends Node2D
## n37 grounding (render only, on the fight's ticks, no RNG): what the King's feet leave on the
## street. KingMotion reports footfalls of the bounding run, the push-off, the stop, a skid and
## a landing; each throws dust (cream puffs with an ink edge, the stall smoke's look) low over the
## ground, and a skid or a hard stop leaves ink scuffs that fade. Drawn under his rig.

const DUST: Color = Color("#EFE6D2")
const PUFF_TICKS: int = 26
const SCUFF_TICKS: int = 110
const MAX_PUFFS: int = 96
const MAX_SCUFFS: int = 220
## A tyre's black mark (KingCarSway): its `which way` is the stretch it covers (m); it stays longer.
const TYRE: StringName = &"tyre"
const TYRE_TICKS: int = 260
const TYRE_W: float = 5.0
## Coins knocked off his chains by a hit (`coins`) and spilled by a stance break (`purse`): they
## fly out, land, lie a moment and fade. [count, throw px].
const COINS: Dictionary[StringName, Array] = {&"coins": [3, 34.0], &"purse": [14, 60.0]}
const COIN_TICKS: int = 110
const COIN_FLY: float = 0.25
const GOLD: Color = Color("#D9A933")
const GOLD_HI: Color = Color("#F6D678")
## Per mark kind: puffs, spread (radians about the throw), throw (px), radius (px).
const KINDS: Dictionary[StringName, Array] = {
	&"step": [3, 0.9, 12.0, 5.0],
	&"push": [6, 1.2, 22.0, 7.0],
	&"stop": [6, 1.0, 20.0, 7.0],
	&"skid": [2, 0.7, 10.0, 5.0],
	&"land": [12, TAU, 30.0, 7.5],
	&"drop": [9, TAU, 26.0, 6.5],
	&"tyre_dust": [1, 1.1, 16.0, 6.0],
	&"steam": [2, 0.9, 26.0, 6.0],
}
## Steam leaves him over his crown, not at his feet (px up the screen: the fx draw under him).
const STEAM_UP: Vector2 = Vector2(0.0, -86.0)
## Kinds that scuff the street, and the scuff's length (px).
const SCUFFS: Dictionary[StringName, float] = {&"stop": 20.0, &"skid": 9.0}
const FOOT_PX: float = 7.0
const SHOCK_PX: float = 4.0
const SHOCK_TICKS: int = 9
## n37: what a mark sounds like, from cues the game already has (audio_cues.json): his footfalls
## are steps on concrete, a landing is the press slam's, a sliding tyre screeches, a thrown plate
## clangs (`clang`: a mark with a sound and nothing drawn). {} = silent.
const CUES: Dictionary[StringName, StringName] = {
	&"step": &"footstep",
	&"push": &"footstep",
	&"stop": &"footstep",
	&"land": &"ghost_press_land",
	&"drop": &"footstep",
	&"tyre": &"tyre_screech",
	&"clang": &"hit_metal",
}

## [at px, drift px, born tick, radius px]
var _puffs: Array[Array] = []
## [from px, to px, born tick, life ticks, width px]
var _scuffs: Array[Array] = []
## [from px, to px, born tick]
var _coins: Array[Array] = []
var _now: int = 0
var _n: int = 0
var _sound: AudioService = null


## Takes KingMotion's marks of this step ([kind, where m, which way]) at sim tick `now`.
func take(marks: Array[Array], now: int) -> void:
	_now = now
	for m: Array in marks:
		var kind: StringName = m[0]
		_voice(kind)
		if kind == &"land":  # his weight shakes the print's plates (the game's own blast shock)
			@warning_ignore("return_value_discarded")
			PlateShock.kick(SHOCK_PX, SHOCK_TICKS, Vector2.DOWN, now)
		var where: Vector2 = m[1]
		var at: Vector2 = BossView.ink_px(where)
		var dir: Vector2 = m[2]
		if COINS.has(kind):
			_spill(kind, at, dir)
			continue
		if kind == TYRE:
			_scuffs.append([BossView.ink_px(where - dir), at, now, TYRE_TICKS, TYRE_W])
			continue
		_throw(kind, at + (STEAM_UP if kind == &"steam" else Vector2.ZERO), dir)
		if SCUFFS.has(kind) and dir != Vector2.ZERO:
			for side: float in [-1.0, 1.0]:
				var foot: Vector2 = at + dir.orthogonal() * side * FOOT_PX
				var length: float = SCUFFS[kind]
				_scuffs.append([foot - dir * length, foot, now, SCUFF_TICKS, 2.5])
	marks.clear()
	while _puffs.size() > MAX_PUFFS:
		_puffs.pop_front()
	while _scuffs.size() > MAX_SCUFFS:
		_scuffs.pop_front()
	queue_redraw()


## The puffs of one mark: thrown against the way he goes (a landing: all round), scattered by
## the golden ratio so no two marks look alike and none needs a random number.
func _throw(kind: StringName, at: Vector2, dir: Vector2) -> void:
	var row: Array = KINDS.get(kind, [])
	if row.is_empty():
		return
	var count: int = row[0]
	var spread: float = row[1]
	var reach: float = row[2]
	var size: float = row[3]
	var back: float = (-dir).angle() if dir != Vector2.ZERO else 0.0
	back = dir.angle() if kind == &"stop" else back  # a stop throws it on ahead
	for i: int in count:
		_n += 1
		var u: float = fposmod(float(_n) * 0.618034, 1.0) - 0.5
		var far: float = 0.5 + fposmod(float(_n) * 0.381966, 1.0)
		var drift: Vector2 = Vector2.from_angle(back + u * spread) * reach * far
		_puffs.append([at + drift * 0.25, drift, _now, size * (0.7 + 0.6 * far)])


## The mark's sound, through the boss fight's own AudioService (BossMusic's: a second service
## would take the listener); none found (a unit test, a view without the music): silent.
func _voice(kind: StringName) -> void:
	if not CUES.has(kind) or not is_inside_tree():
		return
	if _sound == null:
		for n: Node in get_tree().root.find_children("*", "BossMusic", true, false):
			_sound = (n as BossMusic).service
	if _sound != null:
		@warning_ignore("return_value_discarded")
		_sound.cue(CUES[kind], _sound.listener_m, _now)


## Coins thrown the way the blow went (a purse: all round), scattered by the golden ratio.
func _spill(kind: StringName, at: Vector2, dir: Vector2) -> void:
	var count: int = COINS[kind][0]
	var reach: float = COINS[kind][1]
	var fan: float = TAU if kind == &"purse" else 1.6
	for i: int in count:
		_n += 1
		var u: float = fposmod(float(_n) * 0.618034, 1.0) - 0.5
		var far: float = 0.45 + fposmod(float(_n) * 0.381966, 1.0)
		var to: Vector2 = at + Vector2.from_angle(dir.angle() + u * fan) * reach * far
		_coins.append([at, to, _now])
	while _coins.size() > MAX_PUFFS:
		_coins.pop_front()


func coins() -> int:
	return _coins.size()


func puffs() -> int:
	return _puffs.size()


func scuffs() -> int:
	return _scuffs.size()


func _draw() -> void:
	for s: Array in _scuffs:
		var born: int = s[2]
		var life: int = s[3]
		var age: float = float(_now - born) / float(life)
		var from: Vector2 = s[0]
		var to: Vector2 = s[1]
		var wide: float = s[4]
		if age < 1.0:
			draw_line(from, to, Color(BossView.INK_INK, 0.55 * (1.0 - age * age)), wide)
	for c: Array in _coins:
		_coin(c)
	for p: Array in _puffs:
		var born: int = p[2]
		var life: float = float(_now - born) / float(PUFF_TICKS)
		if life >= 1.0 or life < 0.0:
			continue
		var out: float = 1.0 - (1.0 - life) * (1.0 - life)
		var at: Vector2 = p[0]
		var drift: Vector2 = p[1]
		var size: float = p[3]
		var c: Vector2 = at + drift * out + Vector2(0.0, -6.0) * life
		var r: float = size * (0.5 + 0.9 * out)
		var a: float = 1.0 - life
		draw_circle(c, r + 1.5, Color(BossView.INK_INK, a * 0.7))
		draw_circle(c, r, Color(DUST, a * 0.95))


## A coin in flight (a low arc for COIN_FLY of its life), then lying where it fell and fading.
func _coin(c: Array) -> void:
	var born: int = c[2]
	var life: float = float(_now - born) / float(COIN_TICKS)
	if life >= 1.0 or life < 0.0:
		return
	var from: Vector2 = c[0]
	var to: Vector2 = c[1]
	var fly: float = minf(life / COIN_FLY, 1.0)
	var at: Vector2 = from.lerp(to, fly) + Vector2(0.0, -26.0 * sin(PI * fly))
	var a: float = 1.0 - smoothstep(0.7, 1.0, life)
	draw_circle(at, 4.6, Color(BossView.INK_INK, a))
	draw_circle(at, 3.4, Color(GOLD, a))
	draw_circle(at + Vector2(-1.0, -1.0), 1.2, Color(GOLD_HI, a))
