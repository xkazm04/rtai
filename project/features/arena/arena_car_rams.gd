class_name ArenaCarRams
extends WorldSystem
## The car against fighters (w07 VC-08, with the seat `--car-seat=on`), registered after the
## stage's VehicleService: every tick each moving car against each exposed live hostile inside its
## footprint grown by the body radius. A closing speed v_n of at least ram_min_mps deals
## ram_k x (v_n - ram_min_mps) fighter hp as `car_ram` / `blown` through CombatArena.damage,
## knocks down from knock_mps (FightAreas' rule), shoves the body along the car, once per car and
## fighter per gap_ticks; the car loses v_n x m_f / (m_c + m_f) (m_f the fighter's bodies.json
## class mass, or vehicle_combat.json ram.mass_by_kind for its archetype: big machines stop a car)
## and takes VehicleDamage.damage_for(dv, true). A car Dent has seized is skipped (DentStage).

const WEAPON: StringName = &"car_ram"

var service: VehicleService = null
var arena: CombatArena = null
var rams: int = 0
var kills: int = 0
var knockdowns: int = 0
var _rules: VehicleCombatRules = VehicleCombatRules.shipped()
## "car id:fighter id" -> the tick that pair may meet again.
var _next: Dictionary[String, int] = {}
var _tick: int = 0


static func attach(world: World, fight: CombatArena, svc: VehicleService) -> ArenaCarRams:
	if not ArenaCarSeat.on():
		return null
	var sys: ArenaCarRams = ArenaCarRams.new()
	sys.service = svc
	sys.arena = fight
	world.add_system(sys)
	return sys


func setup(_ctx: WorldContext) -> void:
	pass


func step(tick: int, _input: TickInput) -> void:
	_tick = tick
	for b: VehicleBody in service.cars:
		if b.speed() < 1.0 or (b.soul_hijacked and b.state != VehicleBody.State.WRECK):
			continue
		for h: Fighter in arena.hostiles:
			if h.alive() and h.exposed and _inside(b, h):
				ram(b, h)


## True when `h`'s body circle overlaps `b`'s drawn hull.
static func _inside(b: VehicleBody, h: Fighter) -> bool:
	var rel: Vector2 = h.pos - b.pos
	var f: float = absf(rel.dot(b.head))
	var s: float = absf(rel.dot(b.head.orthogonal()))
	return f < VehicleContacts.HALF_L + h.radius_m and s < VehicleContacts.HALF_W + h.radius_m


## One contact of car `b` with fighter `h` (gap, damage, knockdown, shove, the car's loss).
func ram(b: VehicleBody, h: Fighter) -> void:
	var key: String = "%d:%d" % [b.id, h.id]
	if _next.get(key, -1) > _tick:
		return
	var dir: Vector2 = (h.pos - b.pos).normalized() if h.pos != b.pos else b.head
	var v_n: float = b.vel.dot(dir)
	var r: Dictionary = _rules.ram
	var v_min: float = _rules.num(r, "ram_min_mps", 3.0)
	if v_n < v_min:
		return
	_next[key] = _tick + int(_rules.num(r, "gap_ticks", 30.0))
	rams += 1
	var m_f: float = mass_of(h)
	var dv: float = v_n * m_f / (b.profile.mass + m_f)
	b.vel -= dir * dv
	@warning_ignore("return_value_discarded")
	service.rules.hurt(b, dv, true)
	if v_n >= _rules.num(r, "knock_mps", 4.0) and arena.areas != null:
		knockdowns += 1
		arena.areas._fx(h).down_ticks = FightAreas.DOWN_TICKS
	h.pos += b.vel.normalized() * 0.6 if b.vel.length() > 0.1 else Vector2.ZERO
	arena.hit_dir = dir
	arena.hit_at = h.pos - dir * h.radius_m
	arena.damage(h, _rules.num(r, "ram_k", 0.25) * (v_n - v_min), 0, WEAPON, &"blown")
	kills += 0 if h.alive() else 1
	arena.struck.emit(h, dir, not h.alive(), WEAPON)


## The fighter's mass: ram.mass_by_kind for its archetype, else its bodies.json class.
func mass_of(h: Fighter) -> float:
	var by_kind: Dictionary = _rules.ram.get("mass_by_kind", {})
	if by_kind.has(String(h.archetype)):
		var m: float = by_kind[String(h.archetype)]
		return m
	return ArenaBodies.table().mass(ArenaBodies.class_of(h))
