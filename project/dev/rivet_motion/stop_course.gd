extends ArenaGame
## n45 stop-turn (dev, windowed): Rivet walks and lets go of the stick, the same four stops four
## times over: bare hands with the switch off, then on, then the pistol off, then on. Drawn only, so
## the switch may change on the way. Every section starts on the same spot. Filmed whole:
## node tools/film/take.mjs res://dev/rivet_motion/stop_course.tscn --out=<mp4> --unit=tick
##   --from=<BEGIN> --frames=<SECTION * 4> -- --weapon=pistol --ppm=64 --clean --silent --start=pad

## Ticks: before the first section, a section, a stop in it (walk, then the stick is let go).
const BEGIN: int = 60
const SECTION: int = 240
const LEG: int = 60
const WALK: int = 32
## Where he walks and where he aims (screen degrees, down is 90): to the camera's left with the aim
## to the left, right with the aim down-right, up with the aim up-left, and last a strafe down past
## an aim to the right that is turned round after half the walk.
const WALKS: PackedInt32Array = [135, 0, 270, 90]
const AIMS: PackedInt32Array = [180, 45, 225, 0]
const STRAFE: float = 0.75
const LAST: int = 3

var _gun: GunHand
var _start: Vector2


func _ready() -> void:
	super._ready()
	_gun = session.stage.arena.gun
	_start = session.stage.arena.rivet.pos
	session.world.loop().set_input(Course.new(session.actions))


func _process(_delta: float) -> void:
	super._process(0.0)
	var at: int = session.tick() - BEGIN
	var part: int = floori(at / float(SECTION))
	if part >= 4:
		_quit()
		return
	if posmod(at, SECTION) == 0 or at < 0:
		session.stage.arena.rivet.pos = _start
		session.pilot.stop()
	var armed: bool = part >= 2
	session.stage.arena.gun = _gun if armed else null
	session.stage.arena.rivet.weapon = &"pistol" if armed else &""
	var want: bool = posmod(part, 2) == 1
	if LaunchArgs.on(RivetStop.FLAG) != want:
		var args: PackedStringArray = _args()
		LaunchArgs.parse(args + PackedStringArray(["--stop-turn-n45=" + ("on" if want else "off")]))


static func _args() -> PackedStringArray:
	var out: PackedStringArray = []
	var given: ArenaArgs = ArenaArgs.parse()
	for flag: String in given.values:
		@warning_ignore("return_value_discarded")
		out.append("%s=%s" % [flag, given.text(flag)])
	return out


class Course:
	extends InputSource
	var _actions: PlayerActions

	func _init(actions: PlayerActions) -> void:
		_actions = actions

	func sample(tick: int) -> TickInput:
		var at: int = maxi(tick - BEGIN, 0) % SECTION
		@warning_ignore("integer_division")
		var leg: int = at / LEG
		var aim: Vector2 = Vector2.from_angle(deg_to_rad(AIMS[leg]))
		var bits: int = PlayerCommand.pack_aim(aim, _actions, 6.0)
		var on: bool = tick >= BEGIN and at % LEG < WALK
		var move: Vector2 = (
			Vector2.from_angle(deg_to_rad(WALKS[leg])) * STRAFE if on else Vector2.ZERO
		)
		@warning_ignore("integer_division")
		if leg == LAST and at % LEG >= WALK / 2:
			move = -move
		move *= TickInput.AXIS_MAX
		return TickInput.new(bits, roundi(move.x), roundi(move.y))
