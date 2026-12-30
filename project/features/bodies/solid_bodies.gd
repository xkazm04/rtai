class_name SolidBodies
extends RefCounted
## --solid-n44: street enemies are solid to Rivet. After the arena's tick his step is walked again
## in short pieces and every living, standing enemy in its way answers by the matrix of
## bodies.json: a walk shoulders a man aside, a sprint or a dash knocks him down, a robot is walked
## round. Whoever walks into the other pays for it: an enemy that steps into Rivet stops where it
## touches him, and a Rivet who stands still is never moved by one. A roll passes while it cannot
## be hit (what cannot hit him cannot hold him) and never stops inside a body. Nothing pens him in:
## a robot he leans on gives ground. Bosses, their adds, the fallen, the thrown and a finisher's
## victim are not here.

const FLAG: String = "--solid-n44"
const EVERYWHERE: String = "all"  # the prologue's stages too
## Shorter than any body, so no piece of a dash jumps over one.
const PIECE_M: float = 0.2
const PASSES: int = 3
const TOUCH_M: float = 0.001
## A move longer than this in one tick is a blink or a respawn, not a step.
const LEAP_M: float = 1.1
## He gets on when he makes this share of his step.
const GETS_ON: float = 0.4

var rules: SolidRules = SolidRules.shared()
## Contacts of the last tick, and the knockdowns so far (views and tests).
var touching: int = 0
var tackles: int = 0
## Ticks he has pushed at a robot without getting on.
var leaning: int = 0
## The side he goes round a robot by (1, -1; 0 = not in contact).
var side: float = 0.0
## Ticks a roll may still carry him out of a body, and its way.
var carry: int = 0
var carry_dir: Vector2 = Vector2.ZERO
## His speed this tick, and who he has knocked down in it.
var step_mps: float = 0.0
var fallen: Dictionary[int, bool] = {}
## How far each man has given way to him so far (m), summed over his shoves: for the drawing only
## (StumbleView), so it is not written into the state.
var shoved: Dictionary[int, Vector2] = {}
var _was: Dictionary[int, Vector2] = {}
var _solid: Array[Fighter] = []


## null with the flag off: nothing is built, stepped or hashed.
static func make() -> SolidBodies:
	return SolidBodies.new() if LaunchArgs.on(FLAG) else null


## The prologue's own: null unless the flag says `all`. Its yard is a scripted fight, tuned and
## pinned with the old contact.
static func make_scripted() -> SolidBodies:
	return SolidBodies.new() if LaunchArgs.value(FLAG) == EVERYWHERE else null


## A living street enemy (not a boss or his adds: ArenaBodies keeps their rule).
static func covers(h: Fighter) -> bool:
	return not h.brain_owned and h.kind == Fighter.Kind.GUARD


## One tick, after everyone moved. Rivet stood at `from` when it began; `clear` takes a spot of his
## out of the walls. Returns the contacts.
func step(arena: CombatArena, from: Vector2, clear: Callable) -> int:
	if not clear.is_valid():
		clear = _off_walls.bind(arena)
	touching = 0
	_solid.clear()
	fallen.clear()
	for h: Fighter in arena.hostiles:
		if covers(h) and _stands(arena, h):
			_solid.append(h)
	var rivet: Fighter = arena.rivet
	var move: Vector2 = rivet.pos - from
	if not rivet.alive() or move.length() > LEAP_M:
		pass
	elif not rivet.exposed:
		var read: RivetRead = RivetRead.of(arena)
		carry = rules.carry_ticks if read == null or read.rolling else 0  # a finisher holds still
		carry_dir = move.normalized() if move != Vector2.ZERO else carry_dir
	elif carry > 0 and _inside(rivet.pos):
		_carry(arena, clear)
	else:
		carry = 0
		_halt(from)
		_walk(arena, from, move, clear)
		_part(arena, clear)
	_was.clear()
	for h: Fighter in _solid:
		_was[h.id] = h.pos
	return touching


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(leaning)
	out.put_32(carry)
	out.put_32(tackles)
	out.put_float(side)


## Standing and in the fight: not dead, not knocked down.
func _stands(arena: CombatArena, h: Fighter) -> bool:
	var fx: FighterFx = arena.areas.effect(h) if arena.areas != null else null
	return h.alive() and (fx == null or fx.down_ticks == 0)


func _inside(at: Vector2) -> bool:
	for h: Fighter in _solid:
		if at.distance_to(h.pos) < rules.reach(h) - TOUCH_M:
			return true
	return false


## An enemy that stepped into him this tick stands where it touched him; the rest of its step goes
## round him.
func _halt(rivet_at: Vector2) -> void:
	for h: Fighter in _solid:
		var out: Vector2 = h.pos - rivet_at
		var d: float = out.length()
		var was: Vector2 = _was.get(h.id, h.pos)
		var keep: float = minf(rules.reach(h), was.distance_to(rivet_at))
		if d < keep and d > 0.0:
			h.pos = rivet_at + out / d * keep
			touching += 1


func _walk(arena: CombatArena, from: Vector2, move: Vector2, clear: Callable) -> void:
	var pieces: int = maxi(1, ceili(move.length() / PIECE_M))
	var piece: Vector2 = move / pieces
	step_mps = move.length() / SimClock.TICK_DT
	var at: Vector2 = from
	var pressed: bool = false
	for i: int in pieces:
		var press: SolidPress = SolidPress.new(self, arena, at, piece)
		at = press.solve(_solid, clear)
		pressed = pressed or press.blocked
		touching += press.contacts
	arena.rivet.pos = at
	if not pressed:
		leaning = 0
		side = 0.0
	elif at.distance_to(from) < move.length() * GETS_ON:
		leaning += 1


## The roll is over and he is still in a body: on, the way he rolled, until he is out.
func _carry(arena: CombatArena, clear: Callable) -> void:
	carry -= 1
	var at: Vector2 = arena.rivet.pos
	arena.rivet.pos = clear.call(at + carry_dir * rules.carry_m)
	if arena.rivet.pos.distance_to(at) < rules.carry_m * GETS_ON:
		carry = 0  # a wall: the body gives way instead
	_part(arena, clear)


## Whoever still overlaps him is moved off a little each tick; one with a wall at its back stays,
## and he is moved instead.
func _part(arena: CombatArena, clear: Callable) -> void:
	var rivet: Fighter = arena.rivet
	for h: Fighter in _solid:
		if fallen.has(h.id):
			continue
		var out: Vector2 = h.pos - rivet.pos
		var gap: float = rules.reach(h) - out.length()
		if gap <= TOUCH_M:
			continue
		var dir: Vector2 = out.normalized() if out.length() > 0.01 else rivet.facing.orthogonal()
		if carry > 0:  # off his line, not along it in front of him
			var off: float = 1.0 if carry_dir.cross(dir) >= 0.0 else -1.0
			dir = carry_dir.orthogonal() * -off
		var by: float = minf(gap, rules.ease_m)
		var had: Vector2 = h.pos
		h.pos = off_walls(arena, h, h.pos + dir * by)
		note(h, had)
		var made: float = (h.pos - had).dot(dir)
		if made < by * GETS_ON:
			rivet.pos = clear.call(rivet.pos - dir * (by - maxf(made, 0.0)))


func note(h: Fighter, had: Vector2) -> void:
	shoved[h.id] = shoved.get(h.id, Vector2.ZERO) + h.pos - had


## A sprint into a man: thrown by the matrix's length, down for its time, his attack over.
func tackle(arena: CombatArena, h: Fighter, dir: Vector2, rule: BodyRule) -> void:
	var by: Vector2 = dir * rule.knockback_m
	if arena.settle != null:
		arena.settle.throw(h, by)
	else:
		h.pos = off_walls(arena, h, h.pos + by)
	fallen[h.id] = true
	tackles += 1
	if rule.down_s <= 0.0:
		return
	StanceBreak.hold(arena, h, 1)
	var fx: FighterFx = PlayerShock.areas_of(arena).effect(h)
	fx.down_ticks = maxi(fx.down_ticks, CombatTuning.ticks(rule.down_s))


static func off_walls(arena: CombatArena, h: Fighter, at: Vector2) -> Vector2:
	return arena.walls.push_out(at, h.radius_m) if arena.walls != null else at


static func _off_walls(at: Vector2, arena: CombatArena) -> Vector2:
	return off_walls(arena, arena.rivet, at)


## He has pushed at robots for lean_s without getting on.
func stuck() -> bool:
	return leaning >= rules.lean_ticks
