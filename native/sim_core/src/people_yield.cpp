// People, part 2 (n45, set_traffic(1)): somebody crossing a road does not walk on the spot against
// the side of a car, nor against what stands at the far kerb. He stops short of it, and when it is
// still there after WAIT_S he goes back the way he came. stuck_ is the seconds he has stood.
// Mirrored by CitySimPeopleYield (GDScript reference sim); parity stays exact.
#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

namespace {
constexpr double WAIT_S = 3.0;
constexpr double LOOK_M = 0.5;
constexpr double HALF_L = 2.75;
constexpr double HALF_W = 1.35;
}  // namespace

// Walker i, about to step along (dx, dy) at spd: stands or turns round instead when he is held.
void CityCore::ped_yield(int i, double dt, double &dx, double &dy, double &spd) {
	bool held = spd <= 0.0 && vmax_[i] > 0.0;
	if (!held && tier_[i] == 0 && (flags_[i] & F_CROSSING) != 0) {
		held = ped_car_ahead(i, dx, dy) || (city_spell_ && ped_car_comes(px_[i], py_[i], dx, dy));
	}
	if (!held) {
		stuck_[i] = 0.0;
		return;
	}
	spd = 0.0;
	stuck_[i] += dt;
	if (stuck_[i] < WAIT_S) return;
	stuck_[i] = 0.0;
	flags_[i] = flags_[i] | F_CROSSING;
	dx = -dx;
	dy = -dy;
}

// A car's hull LOOK_M ahead, and he walks towards it.
bool CityCore::ped_car_ahead(int i, double dx, double dy) {
	int n = query(px_[i], py_[i], 1, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (alive_[j] == 0 || (kind_[j] != K_CAR && kind_[j] != K_PCAR)) continue;
		double rx = px_[i] - px_[j], ry = py_[i] - py_[j];
		if (rx * dx + ry * dy >= 0.0) continue;
		rx += dx * LOOK_M;
		ry += dy * LOOK_M;
		double f = rx * hx_[j] + ry * hy_[j], s = rx * hy_[j] - ry * hx_[j];
		if (std::fabs(f) < HALF_L && std::fabs(s) < HALF_W) return true;
	}
	return false;
}

}  // namespace gtai::sim
