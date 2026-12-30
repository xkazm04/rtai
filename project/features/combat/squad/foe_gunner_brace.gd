class_name FoeGunnerBrace
extends RefCounted
## n45 (`--gunner-tell-n45`, render only): the robot gunner says with his body that five shells are
## coming. He drops into a wide squat and swings the shoulder cannon down until it points at Rivet,
## sinks behind it while he aims, is kicked by every shell, and gets up again. The fight's own
## clocks choose the drawing; nothing here tells the fight anything.

const FLAG: String = "--gunner-tell-n45"
const SHEET: String = "robot_gunner_brace.png"
## The sheet's rows: the cannon coming down (and going up), braced, a shell leaves, its kick.
const DOWN: int = 0
const BRACED: int = 1
const SHELL: int = 2
const KICK: int = 3
## Ticks of the wind-up in which the cannon comes down.
const DROP_TICKS: int = 9
## Ticks of a shell with the flame, then with the kick alone.
const FLAME_TICKS: int = 2
const KICK_TICKS: int = 5
## Ticks in which he gets up after the last shell, or after a wind-up that was broken off.
const RISE_TICKS: int = 7
## He lands in the squat this much flatter and springs back, then sinks this much while he aims.
const LAND_K: float = 0.13
const LAND_TICKS: int = 9
const SINK_K: float = 0.07

static var _sheets: Dictionary[String, CastCards.Sheets] = {}

## The row of SHEET to draw now, or -1: he is not at the cannon.
var row: int = -1
## His height against the drawing's, about the ground he stands on.
var tall: float = 1.0
## Where the fight has him (m): the host sets it before `read`.
var pos: Vector2 = Vector2.ZERO
## Metres from where the fight has him to where he is drawn. It walks him aside on the tick after
## the last shell: his boots stay through that kick, and he is back in place when he has got up.
var lag: Vector2 = Vector2.ZERO
var _stood: Vector2 = Vector2.ZERO
var _tick: int = -1
var _busy_at: int = -1000
var _mans: bool = false


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## His sheets with the braced cannon in the place of the attack drawings.
static func sheets_of(shipped: CastCards.Sheets) -> CastCards.Sheets:
	if not _sheets.has(shipped.attack):
		var own: CastCards.Sheets = CastCards.Sheets.new()
		for named: String in [
			"archetype", "body_scale", "build_jitter", "walk", "run", "hit", "fall"
		]:
			own.set(named, shipped.get(named))
		own.attack = shipped.attack.get_base_dir().path_join(SHEET)
		_sheets[shipped.attack] = own
	return _sheets[shipped.attack]


## Reads the wind-up (`left` of `told` ticks to go) or the salvo (`rounds` to come, the last shell
## `age` ticks ago) at sim tick `now`. The same tick read twice gives the same drawing.
func read(now: int, left: int, told: int, rounds: int, age: int) -> void:
	if now == _tick:
		return
	_tick = now
	tall = 1.0
	lag = Vector2.ZERO
	_mans = _mans or left > 0
	var fires: bool = age >= 0 and age <= KICK_TICKS
	if left > 0:
		_wind_up(maxi(told - left, 0), told)
	elif not _mans:
		return
	elif fires:
		row = SHELL if age < FLAME_TICKS else KICK
		lag = _stood - pos if rounds == 0 and age > 0 else Vector2.ZERO
	elif rounds > 0:
		row = BRACED
	else:
		_mans = now - _busy_at <= RISE_TICKS
		row = DOWN if _mans else -1
		var up: float = float(now - _busy_at) / (RISE_TICKS + 1)
		lag = (_stood - pos) * (1.0 - smoothstep(0.0, 1.0, up)) if _mans else Vector2.ZERO
		return
	_busy_at = now
	if lag == Vector2.ZERO:
		_stood = pos


func _wind_up(age: int, told: int) -> void:
	if age < DROP_TICKS:
		row = DOWN
		return
	row = BRACED
	var since: float = age - DROP_TICKS
	var hit: float = maxf(1.0 - since / LAND_TICKS, 0.0)
	var aimed: float = smoothstep(0.0, 1.0, since / maxf(told - DROP_TICKS, 1.0))
	tall = 1.0 - LAND_K * hit * hit - SINK_K * aimed


## Shorter about the ground point `ground`: the boots stay, what is above them comes down.
static func sunk(card: Transform2D, ground: Vector2, height: float) -> Transform2D:
	var press: Transform2D = Transform2D(0.0, Vector2(1.0, height), 0.0, Vector2.ZERO)
	return Transform2D(0.0, ground) * press * Transform2D(0.0, -ground) * card
