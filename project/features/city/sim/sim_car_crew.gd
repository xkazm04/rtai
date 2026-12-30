class_name CitySimCarCrew
extends RefCounted
## n45 (--free-spot-n45, CitySimBackend.set_free_spot(1)): what comes and goes in the picture (twin
## of native car_crew.cpp, op for op). A stuck car leaves only where nobody can see it. A parked
## police car's crew gets out at its doors, one officer every CREW_GAP_S: each starts under the roof
## at the front or the rear door and walks to the place he used to stand at in one frame (M_OUT;
## jx, jy that place, stuck the seconds he has left; the car's sy the seconds to the next one).

var _s: CitySimState
var _p: CitySimPolice


func _init(state: CitySimState, police: CitySimPolice) -> void:
	_s = state
	_p = police


static func in_picture(s: CitySimState, i: int) -> bool:
	return absf(s.px[i] - s.camx) < SimConst.SEEN_X_M and absf(s.py[i] - s.camy) < SimConst.SEEN_Y_M


## Officer i, just spawned in a car, walks to (x, y) before anything else; `late` s of his first
## round's delay are already over (CityCore::get_out).
static func get_out(s: CitySimState, i: int, x: float, y: float, late: float) -> void:
	if i < 0 or i >= SimConst.CAP or s.alive[i] == 0 or s.kind[i] != SimConst.K_COP:
		return
	s.mode[i] = SimConst.M_OUT
	s.jx[i] = x
	s.jy[i] = y
	s.stuck[i] = SimConst.CREW_OUT_S
	s.t2[i] -= late


## A parked car with officers still in it (CityCore::crew_step). hv: its heading after its step.
func step(i: int, x: float, y: float, hv: PackedFloat64Array, dt: float) -> void:
	if _s.heat < 0 or (_s.flags[i] & SimConst.F_PARKED) == 0:
		_s.crew[i] = 0  # called off: it drives on with them
		return
	_s.sy[i] -= dt
	if _s.sy[i] > 0.0:
		return
	var squad: bool = _s.heat >= 3
	var n: int = int(_p.tune[SimConst.PT_SQUAD if squad else SimConst.PT_CREW])
	var k: int = n - _s.crew[i] if n > _s.crew[i] else 0
	_s.crew[i] -= 1
	_s.sy[i] = SimConst.CREW_GAP_S
	var sx: float = -hv[1]
	var sy: float = hv[0]
	if sx * (_p.heat_x - x) + sy * (_p.heat_y - y) < 0.0:
		sx = -sx
		sy = -sy
	var door: float = SimConst.CREW_FRONT_M if k % 2 == 0 else SimConst.CREW_REAR_M
	var along: float = 0.7 * float(n - 1) - float(k >> 1) * 1.4  # the front ones go to the front
	if k % 2 == 1:
		along = -along
	var spec: PackedFloat64Array = PackedFloat64Array(
		[
			SimConst.K_COP,
			x + sx * SimConst.CREW_SEAT_M + hv[0] * door,
			y + sy * SimConst.CREW_SEAT_M + hv[1] * door,
			sx,
			sy
		]
	)
	var look: float = _p.tune[SimConst.PT_SQUAD_V0 + k % 2] if squad else SimConst.ART_COP
	var fl: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED | SimConst.F_CREW
	spec.append_array(PackedFloat64Array([look, fl, 3.4, 0.0, 0.0]))
	var j: int = _s.spawn(spec)
	var late: float = float(k) * SimConst.CREW_GAP_S
	get_out(_s, j, x + sx * 2.0 + hv[0] * along, y + sy * 2.0 + hv[1] * along, late)


## One step to his place; false once he is there (or out of time) and does what an officer does
## (CityCore::cop_out).
static func out(s: CitySimState, people: CitySimPeople, i: int, dt: float) -> bool:
	var ax: float = s.jx[i] - s.px[i]
	var ay: float = s.jy[i] - s.py[i]
	var l: float = sqrt(ax * ax + ay * ay)
	s.stuck[i] -= dt
	if l < SimConst.CREW_OUT_V * dt or s.stuck[i] <= 0.0:
		s.mode[i] = SimConst.M_WALK
		s.stuck[i] = 0.0
		return false
	s.t2[i] -= dt
	s.t1[i] -= dt
	people.cop_move(i, ax / l, ay / l, SimConst.CREW_OUT_V, dt)
	return true
