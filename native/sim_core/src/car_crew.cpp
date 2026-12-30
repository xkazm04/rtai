// n45 free spot (--free-spot-n45, set_free_spot(1)): what comes and goes in the picture. A car that
// is stuck leaves only where nobody can see it, and a parked police car's crew gets out at its doors,
// one officer every CREW_GAP_S: each starts under the roof at the front or the rear door and walks to
// the place he used to stand at in one frame (M_OUT, jx_ jy_ the place, stuck_ the s he has left).
// GDScript reference: project/features/city/sim/sim_car_crew.gd (op for op, parity).
#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

bool CityCore::in_picture(int i) const {
	return std::fabs(px_[i] - camx_) < SEEN_X_M && std::fabs(py_[i] - camy_) < SEEN_Y_M;
}

void CityCore::get_out(int i, double x, double y, double late) {
	if (i < 0 || i >= CAP || alive_[i] == 0 || kind_[i] != K_COP) return;
	mode_[i] = M_OUT;
	jx_[i] = x;
	jy_[i] = y;
	stuck_[i] = CREW_OUT_S;
	t2_[i] -= late;
}

void CityCore::crew_step(const Car &c, double dt) {
	int i = c.i;
	if (heat_level_ < 0 || (flags_[i] & F_PARKED) == 0) {  // called off: it drives on with them
		crew_[i] = 0;
		return;
	}
	sy_[i] -= dt;
	if (sy_[i] > 0.0) return;
	bool squad = heat_level_ >= 3;
	int n = (int)pol_[squad ? PT_SQUAD : PT_CREW];
	int k = n > (int)crew_[i] ? n - (int)crew_[i] : 0;
	crew_[i] = (uint8_t)(crew_[i] - 1);
	sy_[i] = CREW_GAP_S;
	double sx = -c.hhy, sy = c.hhx;
	if (sx * (heat_x_ - c.x) + sy * (heat_y_ - c.y) < 0.0) {
		sx = -sx;
		sy = -sy;
	}
	double door = k % 2 == 0 ? CREW_FRONT_M : CREW_REAR_M;  // the front ones go to the front
	double along = 0.7 * (double)(n - 1) - (double)(k / 2) * 1.4;
	if (k % 2 == 1) along = -along;
	double spec[SP_LEN] = {(double)K_COP, c.x + sx * CREW_SEAT_M + c.hhx * door,
		c.y + sy * CREW_SEAT_M + c.hhy * door, sx, sy,
		squad ? pol_[PT_SQUAD_V0 + k % 2] : (double)ART_COP,
		(double)(F_PROMOTED | F_ENGAGED | F_CREW), 3.4, 0.0, 0.0};
	int j = spawn(spec);
	get_out(j, c.x + sx * 2.0 + c.hhx * along, c.y + sy * 2.0 + c.hhy * along,
			(double)k * CREW_GAP_S);
}

// One step to his place; false once he is there (or out of time) and does what an officer does.
bool CityCore::cop_out(int i, double dt) {
	double ax = jx_[i] - px_[i], ay = jy_[i] - py_[i];
	double l = std::sqrt(ax * ax + ay * ay);
	stuck_[i] -= dt;
	if (l < CREW_OUT_V * dt || stuck_[i] <= 0.0) {
		mode_[i] = M_WALK;
		stuck_[i] = 0.0;
		return false;
	}
	t2_[i] -= dt;
	t1_[i] -= dt;
	person_move(i, px_[i], py_[i], ax / l, ay / l, CREW_OUT_V, dt);
	return true;
}

}  // namespace gtai::sim
