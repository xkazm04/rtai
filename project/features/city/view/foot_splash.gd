class_name FootSplash
extends Node
## n40 gfx (--look-n40): feet in the rain. Once the street is wet (StreetWear.wet, a rain place or
## a rain sky), every living fighter that has moved STEP_M since its last splash lays one where
## it has just passed: a ring that widens and fades over LIFE drawn frames, printed by the street
## wear pass under everything (StreetWear.set_splash). So a running Rivet and a charging
## squad leave a trail of splashes, and a fighter who stands still leaves none. Ages count drawn
## frames (as CarWake's track does); render only, it reads fighter positions and writes nothing.

const STEP_M: float = 0.9
const LIFE: int = 40
## Below this wetness the street is dry enough that feet raise no water.
const MIN_WET: float = 0.15
## The most fighters read per frame (Rivet first, then the nearest hostiles in list order).
const MAX_FEET: int = 12
## Where between its last splash and where it stands a splash lands (behind the body, not under it).
const BEHIND: float = 0.45

var arena: CombatArena = null
var at: PackedVector2Array = PackedVector2Array()
var born: PackedInt32Array = PackedInt32Array()
var frame: int = 0
## fighter instance id -> where it last splashed (m)
var _last: Dictionary[int, Vector2] = {}


## Made under `parent` for `combat`; null unless the n40 look is on.
static func attach(parent: Node, combat: CombatArena) -> FootSplash:
	if not LookN40.on() or combat == null:
		return null
	var s: FootSplash = FootSplash.new()
	s.arena = combat
	parent.add_child(s)
	return s


func _process(_delta: float) -> void:
	var feet: Array[Fighter] = []
	if arena.rivet != null:
		feet.append(arena.rivet)
	feet.append_array(arena.hostiles.slice(0, MAX_FEET - feet.size()))
	step(feet, StreetWear.wet)
	if StreetWear.live != null:
		StreetWear.live.set_splash(rows_now())


## One drawn frame: ages the splashes, lays one for each fighter in `feet` that moved on while the
## street is `wet`.
func step(feet: Array[Fighter], wet: float) -> void:
	frame += 1
	while not born.is_empty() and frame - born[0] >= LIFE:
		at.remove_at(0)
		born.remove_at(0)
	if wet < MIN_WET:
		_last.clear()
		return
	for f: Fighter in feet:
		if not f.alive():
			continue
		var key: int = f.get_instance_id()
		var last: Vector2 = _last.get(key, Vector2.INF)
		if last != Vector2.INF and f.pos.distance_to(last) < STEP_M:
			continue
		_last[key] = f.pos
		if last == Vector2.INF:
			continue  # the first sighting only marks the spot
		lay(last.lerp(f.pos, BEHIND))


func lay(p: Vector2) -> void:
	if at.size() >= StreetWear.SPLASH_MAX:
		at.remove_at(0)
		born.remove_at(0)
	@warning_ignore("return_value_discarded")
	at.append(p)
	@warning_ignore("return_value_discarded")
	born.append(frame)


## The splashes as shader rows (x m, y m, age 0..1, 0), oldest first.
func rows_now() -> PackedVector4Array:
	var out: PackedVector4Array = PackedVector4Array()
	for i: int in at.size():
		@warning_ignore("return_value_discarded")
		out.append(Vector4(at[i].x, at[i].y, float(frame - born[i]) / float(LIFE), 0.0))
	return out
