// Cars, part 7 (n45, set_swing_back(1) over the tidy traffic; 0 = the parts above alone): the car on
// its way back into its lane from round an obstacle meets one that comes. It rolls on while its
// next metre stays clear of that car and its own lane is free; the other waits until it is out of
// its way. Mirrored by CitySimCarBack (GDScript reference sim); parity stays exact.
#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

namespace {
constexpr double OFF_M = 1.0;    // this far off its lane line a car is still on its way back
constexpr double PAST_M = 18.0;  // the obstacle it went round is this near behind it
constexpr double LANES_M = 6.0;   // across both lanes
constexpr double AWAY_M = 2.6;   // across: hulls this far apart go by each other
constexpr double AIM_M = 4.0;     // it steers for a point this far ahead (6 m otherwise)
constexpr double BACK_M = 5.0;    // the obstacle this far behind: it turns in (7 m otherwise)
constexpr double HOLD_M = 24.0;   // one that comes leaves this much to one still out (16 m otherwise)
constexpr double SEE_M = 36.0;    // and sees it this far off (26 m otherwise)
constexpr double YIELD_M = 34.0;  // hardly out and one comes this near: it lets that one by
constexpr double ROLL_V = 4.0;
constexpr double ROLL_M = 1.2;   // its next metre, longer than it needs to stop
constexpr double LOOK_S = 0.5;   // and where the other one is by then
constexpr double KEEP_M = 0.4;   // air between the hulls
constexpr double HALF_L = 2.9;   // a van
constexpr double HALF_W = 1.08;

// Two hulls with (dx, dy) between their middles keep KEEP_M of air on one of their four axes.
bool apart(double dx, double dy, double ax, double ay, double bx, double by) {
	double c = std::fabs(ax * bx + ay * by), s = std::fabs(ax * by - ay * bx);
	double along = HALF_L + HALF_L * c + HALF_W * s + KEEP_M;
	double beside = HALF_W + HALF_L * s + HALF_W * c + KEEP_M;
	return std::fabs(dx * ax + dy * ay) >= along || std::fabs(dx * ay - dy * ax) >= beside ||
			std::fabs(dx * bx + dy * by) >= along || std::fabs(dx * by - dy * bx) >= beside;
}
}  // namespace

// Car i, driving in direction d, is off its lane line and an obstacle stands in that lane behind it: it
// comes back from round it (a car that turns into a street is off its line too).
bool CityCore::back_out(int i, int d) const {
	bool horiz = d == 0 || d == 2;
	if (std::fabs((horiz ? py_[i] : px_[i]) - lane_[i]) <= OFF_M) return false;
	for (int k = 0; k < obst_n_; k++) {
		double ox = obst_[k * 2], oy = obst_[k * 2 + 1];
		double al = (ox - px_[i]) * DX[d] + (oy - py_[i]) * DY[d];
		if (al < 0.0 && al > -PAST_M && std::fabs((horiz ? oy : ox) - lane_[i]) < 1.8) return true;
	}
	return false;
}

// Car c is on its way back and its own lane is free for it.
bool CityCore::back_begin(Car &c) {
	if (!swing_back_ || (flags_[c.i] & F_PASSING) != 0) return false;
	if (!back_out(c.i, c.d) || c.hhx * c.ddx + c.hhy * c.ddy < 0.7) return false;
	return tidy_free(c, lane_[c.i], -7.0, 9.0);
}

double CityCore::back_aim(const Car &c) const {
	return swing_back_ && (flags_[c.i] & F_PASSING) == 0 && back_out(c.i, c.d) ? AIM_M : 6.0;
}

double CityCore::back_past(double was) const { return swing_back_ ? BACK_M : was; }

// Car j comes round an obstacle on car c's side of the road.
bool CityCore::back_comes(const Car &c, int j) const {
	return swing_back_ && dir_[j] == (c.d + 2) % 4 && (flags_[j] & F_PASSING) != 0;
}

double CityCore::back_hold(const Car &c, int j) const { return back_comes(c, j) ? HOLD_M : 16.0; }

double CityCore::back_see(const Car &c, int j) const { return back_comes(c, j) ? SEE_M : 26.0; }

// Car c has just begun to pull out and one comes on line `other`: that one has the way.
bool CityCore::back_yield(const Car &c, double other) {
	double at = c.d == 0 || c.d == 2 ? c.y : c.x;
	return swing_back_ && std::fabs(at - lane_[c.i]) <= OFF_M && !tidy_free(c, other, 0.0, YIELD_M);
}

// The speed car j, al metres ahead and facing it, allows the one on its way back.
double CityCore::back_meet(const Car &c, int j, double al) const {
	double was = maxf(0.0, al - 8.0) * 0.8;
	double dx = px_[j] + hx_[j] * v_[j] * LOOK_S - (c.x + c.hhx * ROLL_M);
	double dy = py_[j] + hy_[j] * v_[j] * LOOK_S - (c.y + c.hhy * ROLL_M);
	return apart(dx, dy, c.hhx, c.hhy, hx_[j], hy_[j]) ? maxf(was, ROLL_V) : 0.0;
}

// How far across car c's way car j counts as in it: one on its way back until it is clear of it.
double CityCore::back_lat(const Car &c, int j, double lane_half) const {
	if (back_comes(c, j)) return LANES_M;
	if (!swing_back_ || dir_[j] != (c.d + 2) % 4 || !back_out(j, dir_[j])) return lane_half;
	return AWAY_M;
}

}  // namespace gtai::sim
