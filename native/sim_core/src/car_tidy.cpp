// Cars, part 5 (n45, set_traffic(1); 0 = the parts above alone): speed and passing of a tidy car.
// Every tier keeps a gap to the car ahead in its lane, yields to what crosses its nose and only
// pulls round an obstacle when it can get back in. The junction is car_cross.cpp. Mirrored by
// CitySimCarTidy (GDScript reference sim); parity stays exact.
#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

namespace {
constexpr double GAP_M = 7.0;        // centre to centre behind a standing car (a van is 5.8 m long)
constexpr double OBST_GAP_M = 7.5;   // from an obstacle point: room to swing out
constexpr double LANE_HALF_M = 1.8;  // a car this near a lane line is on it
constexpr double PASS_WAIT_S = 2.5;
constexpr double PASS_BACK_M = 7.0;
constexpr double PASS_V = 8.0;
constexpr double PASS_CLEAR_M = 56.0;  // free oncoming road before it pulls out
constexpr double TURNED = 0.7;       // heading along the lane: under it the car is still turning
constexpr double TURN_BACK_V = 3.5;  // a U-turn at a dead end
constexpr double NOSE_M = 2.6;       // who stands beside the car, not before its nose, does not hold it
}  // namespace

double CityCore::tidy_speed(Car &c) {
	int i = c.i;
	double vdes = minf(vmax_[i], c.cap);
	if (c.hhx * c.ddx + c.hhy * c.ddy < TURNED) vdes = minf(vdes, ndir_[i] < 0 ? TURN_BACK_V : 7.0);
	if (ndir_[i] >= 0 && ndir_[i] != c.d) vdes = minf(vdes, 7.0);
	if (flags_[i] & F_PASSING) vdes = minf(vdes, PASS_V);
	if (c.waiting) {
		double dist = (jx_[i] - c.x) * c.ddx + (jy_[i] - c.y) * c.ddy - 14.0;
		vdes = minf(vdes, maxf(0.0, dist));
	}
	c.back = back_begin(c);
	int n = query(c.x + c.hhx * 8.0, c.y + c.hhy * 8.0, swing_back_ ? 7 : 4, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (j == i || alive_[j] == 0) continue;
		if (kind_[j] == K_CAR || kind_[j] == K_PCAR) vdes = minf(vdes, tidy_behind(c, j));
		else if (mode_[j] != M_DEAD) {
			double rx = px_[j] - c.x, ry = py_[j] - c.y;
			double f = rx * c.hhx + ry * c.hhy;
			double s = std::fabs(rx * c.hhy - ry * c.hhx);
			if (f > NOSE_M && f < 7.0 && s < 1.6) vdes = minf(vdes, maxf(0.0, f - 3.0) * 1.5);
		}
	}
	for (int k = 0; k < obst_n_; k++) {
		double rx = obst_[k * 2] - c.x, ry = obst_[k * 2 + 1] - c.y;
		double f = rx * c.hhx + ry * c.hhy;
		double s = std::fabs(rx * c.hhy - ry * c.hhx);
		if (f > 0.0 && f < 14.0 && s < 2.1) vdes = minf(vdes, maxf(0.0, f - OBST_GAP_M) * 1.4);
	}
	return vdes;
}

// The speed car j allows: behind it in the lane its speed and the gap, facing it a long brake, across
// the nose a stop (of two that block each other the lower slot goes first).
double CityCore::tidy_behind(Car &c, int j) {
	double rx = px_[j] - c.x, ry = py_[j] - c.y;
	double al = rx * c.ddx + ry * c.ddy, lat = std::fabs(rx * c.ddy - ry * c.ddx);
	double turn = hx_[j] * c.ddx + hy_[j] * c.ddy;
	double lead = maxf(0.0, v_[j] * turn);
	bool straight = c.hhx * c.ddx + c.hhy * c.ddy >= TURNED;
	if (straight && lat < LANE_HALF_M && turn > 0.5) {
		if (al < 0.0 || al > 20.0 || (al == 0.0 && j > c.i)) return vmax_[c.i];
		if (al < 9.0 && (flags_[j] & F_PARKED) == 0) c.queued = true;
		return maxf(0.0, lead + (al - GAP_M) * 1.4);
	}
	// one that swings into this lane from the side (a U-turn, a turn at the junction)
	if (straight && dir_[j] == c.d && lane_[j] == lane_[c.i] && lat < 6.0 && al > 0.0 && al < 20.0 &&
			(flags_[j] & F_PASSING) == 0) {
		return maxf(0.0, lead + (al - GAP_M) * 1.4);
	}
	// one that turns back at the dead end ahead: its tail still swings through this lane
	if (straight && dir_[j] == (c.d + 2) % 4 && ndir_[j] < 0 && turn > -0.97 && lat >= LANE_HALF_M &&
			lat < 4.5 && al > 0.0 && al < 14.0) {
		return maxf(0.0, al - 9.0) * 1.4;
	}
	bool faces = turn < -0.5 && al > 0.0 && al < back_see(c, j);
	if (c.back && faces) return back_meet(c, j, al);
	if (straight && faces && lat < back_lat(c, j, LANE_HALF_M)) {
		// the one passing has the way until it is back in its lane
		bool out = std::fabs((c.d == 0 || c.d == 2 ? c.y : c.x) - lane_[c.i]) > 1.0;
		return maxf(0.0, al - (out ? 8.0 : back_hold(c, j))) * 0.8;
	}
	double f = rx * c.hhx + ry * c.hhy, s = std::fabs(rx * c.hhy - ry * c.hhx);
	if (!(f > 0.0 && f < 9.0 && s < 1.9)) return vmax_[c.i];
	double g = -(rx * hx_[j] + ry * hy_[j]), t = std::fabs(rx * hy_[j] - ry * hx_[j]);
	if (g > 0.0 && g < 9.0 && t < 1.9 && j > c.i) return vmax_[c.i];
	return maxf(0.0, f - 5.5) * 1.4;
}

// Round an obstacle in the own lane: car_pass's rule, plus room to come back in, and near a junction
// only once it is this car's.
void CityCore::tidy_pass(Car &c) {
	int i = c.i;
	c.ln = lane_[i];
	double other = lane_[i] - 2.0 * LANE_OFF[c.d];
	bool passing = (flags_[i] & F_PASSING) != 0;
	if (tier_[i] != 0) passing = false;
	else if (passing) {
		passing = (car_obst_in(c, lane_[i], -back_past(PASS_BACK_M), 14.0) ||
				!tidy_free(c, lane_[i], -7.0, 9.0)) && !back_yield(c, other);
	} else if (stuck_[i] > PASS_WAIT_S && car_obst_in(c, lane_[i], 0.0, 12.0) &&
			!car_obst_in(c, other, -6.0, 22.0) && tidy_free(c, other, -8.0, PASS_CLEAR_M) &&
			tidy_free(c, lane_[i], 2.0, 36.0)) {
		passing = ndir_[i] < 0 || res_[i] >= 0 || (cross_room(c) && !cross_taken(c));
		if (passing && ndir_[i] >= 0) res_[i] = floori(jy_[i] / 8.0) * TW + floori(jx_[i] / 8.0);
	}
	if (passing) {
		flags_[i] = (uint8_t)(flags_[i] | F_PASSING);
		c.ln = other;
	} else flags_[i] = (uint8_t)(flags_[i] & ~F_PASSING);
}

// No car on lane line ln, or steering for it, within (a, b) metres along the car's direction.
bool CityCore::tidy_free(const Car &c, double ln, double a, double b) {
	bool horiz = c.d == 0 || c.d == 2;
	double m = (a + b) * 0.5;
	int r = floori((b - m) / HC) + 1;
	int n = query(horiz ? c.x + c.ddx * m : ln, horiz ? ln : c.y + c.ddy * m, r, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (j == c.i || alive_[j] == 0 || (kind_[j] != K_CAR && kind_[j] != K_PCAR)) continue;
		double al = (px_[j] - c.x) * c.ddx + (py_[j] - c.y) * c.ddy;
		double lat = std::fabs((horiz ? py_[j] : px_[j]) - ln);
		if (!(al > a && al < b)) continue;
		if (lat < LANE_HALF_M || (lane_[j] == ln && lat < 6.0 && dir_[j] % 2 == c.d % 2)) return false;
	}
	return true;
}

}  // namespace gtai::sim
