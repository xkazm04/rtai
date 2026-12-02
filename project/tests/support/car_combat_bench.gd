class_name CarCombatBench
extends RefCounted
## Test support for scenario_car_combat (w07 VC-02..VC-05): a bare CombatArena with FightAreas,
## arena walls, a VehicleService of parked cars and (when car combat is on) ArenaCarCombat, stepped
## in the stage's order: cull, arena, cars, car combat. Fire is scripted, brains are off.

const GUARDS: Array[Vector2] = [Vector2(-3, -12), Vector2(0, -12), Vector2(3, -12)]
const RIVET_BEHIND: Vector2 = Vector2(0, VehicleContacts.HALF_W + 1.5)
const CARS: Array[Vector2] = [Vector2(-2.6, 0), Vector2(0, 0), Vector2(2.6, 0)]
const COPS: Array[Vector2] = [
	Vector2(-1.2, 2.6), Vector2(1.4, 2.4), Vector2(0.5, -2.8), Vector2(-7, 2), Vector2(7.5, -1)
]
const THUGS: Array[Vector2] = [Vector2(-4.5, -2.5), Vector2(5, 3)]

var arena: CombatArena
var walls: ArenaWalls = ArenaWalls.new()
var dodges: ArenaDodges = ArenaDodges.new()
var svc: VehicleService = VehicleService.new()
var combat: ArenaCarCombat = null
var bus: EventBus
var tick: int = 0
var rivet_hits: int = 0
var deaths: Dictionary[StringName, int] = {}


func _init(car_combat: bool) -> void:
	bus = EventBus.new()
	var data: DataStore = DataStore.new()
	var ctx: WorldContext = World.build_context(bus, data, 1)
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(1).stream(&"combat"))
	arena.areas = FightAreas.new()
	arena.walls = walls
	arena.rivet.hp = 1000.0
	arena.rivet.max_hp = 1000.0
	svc.setup(ctx)
	if car_combat:
		combat = ArenaCarCombat.new()
		combat.service = svc
		combat.walls = walls
		combat.arena = arena
		combat.setup(ctx)
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(_on_damaged)
	data.free()


func free_all() -> void:
	bus.free()


func _on_damaged(
	victim: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float
) -> void:
	if victim == arena.rivet and amount > 0.0:
		rivet_hits += 1
	if not victim.alive():
		deaths[weapon] = deaths.get(weapon, 0) + 1


func step() -> void:
	RivetBlast.cull_at_tick(dodges, arena, walls, tick)
	arena.step(tick)
	svc.step(tick, TickInput.new())
	if combat != null:
		combat.step(tick, TickInput.new())
	tick += 1


func shoot(from: Vector2, to: Vector2, weapon: StringName, damage: float, by_rivet: bool) -> Shot:
	var s: Shot = Shot.new()
	s.weapon = weapon
	s.pos = from
	s.origin = from
	s.from_rivet = by_rivet
	s.damage = damage
	s.shooter_id = 0 if by_rivet else 900
	var w: WeaponSpec = WeaponTable.shipped().weapons.get(weapon, null)
	s.spec = w if by_rivet else null
	s.vel = from.direction_to(to) * (w.speed_mps if w != null else 40.0)
	s.left_m = from.distance_to(to) + 10.0
	arena.shots.append(s)
	return s


static func cover(car_combat: bool, ticks: int) -> Dictionary:
	var b: CarCombatBench = CarCombatBench.new(car_combat)
	@warning_ignore("return_value_discarded")
	b.svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	if b.combat != null:
		b.combat.refresh()
	b.arena.rivet.pos = RIVET_BEHIND
	var fired: int = 0
	for t: int in ticks:
		if t % 24 == 0:
			for g: int in GUARDS.size():
				var jitter: Vector2 = Vector2(((floori(t / 24.0) + g) % 5 - 2) * 0.15, 0.0)
				@warning_ignore("return_value_discarded")
				b.shoot(GUARDS[g], RIVET_BEHIND + jitter, &"pistol", 1.0, false)
				fired += 1
		b.step()
	var out: Dictionary = {
		"fired": fired,
		"rivet_hits": b.rivet_hits,
		"car_stopped": b.dodges.blocked,
		"car_hp_lost": snappedf(b.svc.cars[0].hp_lost, 0.01),
		"car_state": b.svc.cars[0].state,
	}
	b.free_all()
	return out


func _foe(id: int, at: Vector2, archetype: StringName, hp: float, radius: float) -> Fighter:
	var f: Fighter = Fighter.make(Fighter.Kind.GUARD, id, at, hp)
	f.archetype = archetype
	f.radius_m = radius
	f.brain_owned = true
	arena.hostiles.append(f)
	return f


static func blast(ticks: int) -> Dictionary:
	var b: CarCombatBench = _blast_field()
	var rocket: WeaponSpec = WeaponTable.shipped().weapons[&"rocket_launcher"]
	@warning_ignore("return_value_discarded")
	b.shoot(Vector2(0, 26), Vector2.ZERO, &"rocket_launcher", rocket.damage * 0.01, true)
	var blast_ticks: Array[int] = []
	var impact: int = -1
	var seen: int = 0
	for t: int in ticks:
		var stopped: int = b.dodges.blocked
		b.step()
		if impact < 0 and b.dodges.blocked > stopped:
			impact = t
		while b.combat.blaster.blasts > seen:
			seen += 1
			blast_ticks.append(t)
	var out: Dictionary = {
		"impact_tick": impact,
		"first_blast_tick": blast_ticks[0] if not blast_ticks.is_empty() else -1,
		"blast_ticks": blast_ticks,
		"blasts": b.combat.blaster.blasts,
		"chains": b.combat.blaster.chains,
		"knockdowns": b.combat.blaster.knockdowns,
		"deaths_by_weapon": b.deaths,
		"cops_within_3m_alive": b._near_cops_alive(),
		"thug_hp": [b.arena.hostiles[5].hp, b.arena.hostiles[6].hp],
	}
	b.free_all()
	return out


## Three sedans side by side, five patrol cops and two robot thugs, Rivet 30 m off.
static func _blast_field() -> CarCombatBench:
	var b: CarCombatBench = CarCombatBench.new(true)
	for at: Vector2 in CARS:
		@warning_ignore("return_value_discarded")
		b.svc.spawn_parked(&"sedan", at, Vector2.DOWN)
	b.combat.refresh()
	for i: int in COPS.size():
		@warning_ignore("return_value_discarded")
		b._foe(100 + i, COPS[i], &"patrol_cop", 1.0, 0.45)
	for i: int in THUGS.size():
		@warning_ignore("return_value_discarded")
		b._foe(200 + i, THUGS[i], &"robot_thug", 6.0, 0.6)
	b.arena.rivet.pos = Vector2(0, 30)
	return b


## Cops standing within 3 m of a car centre still alive.
func _near_cops_alive() -> int:
	var n: int = 0
	for c: Fighter in arena.hostiles:
		if c.archetype != &"patrol_cop":
			continue
		var d: float = INF
		for at: Vector2 in CARS:
			d = minf(d, c.pos.distance_to(at))
		n += 1 if c.alive() and d <= 3.0 else 0
	return n
