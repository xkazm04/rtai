// People, part 4 (n45, set_city_spell(1)): a walker looks where he goes. At the kerb he turns to
// where the pavement goes on, not round and round in a corner; he starts over the road when no car
// comes, and on the road he lets one by that would be on him, instead of stepping before its nose.
// Mirrored by CitySimPeopleLook (GDScript reference sim); parity stays exact.
#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

namespace {
constexpr int RUN_CELLS = 5;       // as far along a pavement he looks
constexpr double ROAD_M = 18.0;    // a car this near, coming, and he does not start
constexpr double SIDE_M = 9.0;
constexpr double MOVES_V = 1.0;
constexpr double HALF_L = 2.75;    // a car's hull with room, as people_yield.cpp
constexpr double HALF_W = 1.35;
constexpr double KEEP_M = 0.25;
constexpr double STEP_M = 1.4;     // a second of his way
constexpr double LOOK_S = 1.1;
}  // namespace

int CityCore::walk_run(double x, double y, double dx, double dy) const {
	for (int k = 1; k <= RUN_CELLS; k++)
		if (cell_at(x + dx * k, y + dy * k) != C_WALK) return k - 1;
	return RUN_CELLS;
}

// Of the two sides (ax, ay), (bx, by) he may turn to, the first becomes the one where the pavement
// is longer, or his way back when both end at once.
void CityCore::ped_turn(double x, double y, double dx, double dy, double &ax, double &ay, double &bx,
		double &by) const {
	int a = walk_run(x, y, ax, ay), b = walk_run(x, y, bx, by);
	if (b > a) {
		double tx = ax, ty = ay;
		ax = bx;
		ay = by;
		bx = tx;
		by = ty;
		a = b;
	}
	if (a < 2 && walk_run(x, y, -dx, -dy) > a) {
		bx = ax;
		by = ay;
		ax = -dx;
		ay = -dy;
	}
}

bool CityCore::car_drives(int j) const {
	return alive_[j] != 0 && v_[j] > MOVES_V && (kind_[j] == K_CAR || kind_[j] == K_PCAR);
}

// No car comes at (x, y) on the road he is about to cross.
bool CityCore::ped_may_cross(double x, double y) {
	int n = query(x, y, 5, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (!car_drives(j)) continue;
		double rx = x - px_[j], ry = y - py_[j];
		double f = rx * hx_[j] + ry * hy_[j];
		if (f > 0.0 && f < ROAD_M && std::fabs(rx * hy_[j] - ry * hx_[j]) < SIDE_M) return false;
	}
	return true;
}

// On the road at (x, y), going (dx, dy): his next step is before a car that would be on him. Not
// when he is in its way already: then he goes on.
bool CityCore::ped_car_comes(double x, double y, double dx, double dy) {
	int n = query(x, y, 4, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (!car_drives(j)) continue;
		double rx = x - px_[j], ry = y - py_[j];
		double f = rx * hx_[j] + ry * hy_[j], s = rx * hy_[j] - ry * hx_[j];
		if (std::fabs(s) < HALF_W || f < -HALF_L || f > HALF_L + v_[j] * LOOK_S) continue;
		double to = s + (dx * hy_[j] - dy * hx_[j]) * STEP_M;
		if (std::fabs(to) < HALF_W + KEEP_M || to * s < 0.0) return true;
	}
	return false;
}

}  // namespace gtai::sim
