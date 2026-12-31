// Cars, part 6 (n45, set_traffic(1)): who may enter a junction. The first car of a lane enters when
// its exit has room for it and nobody whose way crosses its own is inside; ways that do not cross
// share the junction; the longest waiting goes first. Cars use t1_ (the side it came from), t2_ (s
// it has waited first at the line of this junction) and sx_ (s its exit was full; let in: s held). Mirrored by CitySimCarCross.
#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

namespace {
constexpr double CLEAR_M = 6.5;   // this far past the centre its tail is off the crossing lanes
constexpr double TURN_S = 4.0;    // a car that waited this long is let in before later ones
constexpr double REPLAN_S = 5.0;  // its exit full this long: another way
constexpr double ROOM_M = 22.0;   // free road past the centre: the car and its gap
constexpr double HELD_S = 3.0;    // let in and standing before the junction this long: others may go
}  // namespace

// How far ahead the car's next junction or dead end is looked for: the nearest within
// CAR_TIDY_AHEAD, so a car that appears close to one does not look past it.
double CityCore::tidy_ahead(const Car &c) const {
	for (double a = 2.0; a < CAR_TIDY_AHEAD; a += 8.0) {
		if (tile_at(c.x + c.ddx * a, c.y + c.ddy * a) == T_INTER) return a;
	}
	return CAR_TIDY_AHEAD;
}

// At a dead end: true once the other lane is free to turn back into; until then it rolls up to it.
bool CityCore::tidy_turn_back(Car &c) {
	double other = lane_[c.i] - 2.0 * LANE_OFF[c.d];
	if (!car_obst_in(c, other, -14.0, 8.0) && tidy_free(c, other, -16.0, 26.0)) return true;
	bool near = tile_at(c.x + c.ddx * 12.0, c.y + c.ddy * 12.0) == T_VOID;
	c.cap = near ? 0.0 : 4.0;
	return false;
}

void CityCore::cross_admit(Car &c, double dt) {
	int i = c.i;
	if (ndir_[i] < 0) return;
	double dist = (jx_[i] - c.x) * c.ddx + (jy_[i] - c.y) * c.ddy;
	if (res_[i] >= 0) {
		cross_give_back(c, dist, dt);
		return;
	}
	if (car_obst_in(c, lane_[i], 0.0, dist - 6.0)) {  // tidy_pass takes it round
		t2_[i] = 0.0;
		return;
	}
	c.waiting = true;
	if (!cross_first(c, dist)) return;
	t2_[i] += dt;
	if (!cross_room(c) || jam_shut(c)) {
		sx_[i] += dt;
		if (sx_[i] > REPLAN_S && !jam_edge(i)) {
			ndir_[i] = -1;
			c.waiting = false;
		}
		return;
	}
	sx_[i] = 0.0;
	if (cross_taken(c)) return;
	t2_[i] = 0.0;
	res_[i] = floori(jy_[i] / 8.0) * TW + floori(jx_[i] / 8.0);
	c.waiting = false;
}

// The car is let in, dist metres before the centre: one that something holds outside the junction
// gives its turn back, or it would shut the junction for every other arm.
void CityCore::cross_give_back(Car &c, double dist, double dt) {
	int i = c.i;
	bool in = dist < CLEAR_M && !jam_edge(i);  // n45 city jam: at its edge it gives the turn back too
	if (in || v_[i] >= 0.3 || (flags_[i] & F_PASSING) != 0) {
		sx_[i] = 0.0;
		return;
	}
	sx_[i] += dt;
	if (sx_[i] > HELD_S) {
		res_[i] = -1;
		t2_[i] = 0.0;
		sx_[i] = 0.0;
	}
}

// No car between this one and the junction centre that is not already let in.
bool CityCore::cross_first(const Car &c, double dist) {
	int jt = floori(jy_[c.i] / 8.0) * TW + floori(jx_[c.i] / 8.0);
	int n = query(c.x + c.ddx * 14.0, c.y + c.ddy * 14.0, 5, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (j == c.i || alive_[j] == 0 || (kind_[j] != K_CAR && kind_[j] != K_PCAR)) continue;
		if (res_[j] == jt) continue;
		double rx = px_[j] - c.x, ry = py_[j] - c.y;
		double al = rx * c.ddx + ry * c.ddy, lat = std::fabs(rx * c.ddy - ry * c.ddx);
		if (al < 0.0 || al > dist || lat >= 1.8 || (al == 0.0 && j > c.i)) continue;
		return false;
	}
	return true;
}

// Room on the exit's lane for one more car: nothing standing within ROOM_M of the centre.
bool CityCore::cross_room(const Car &c) {
	int i = c.i, nd = ndir_[i];
	bool horiz = nd == 0 || nd == 2;
	for (int k = 0; k < obst_n_; k++) {
		double e = (obst_[k * 2] - jx_[i]) * DX[nd] + (obst_[k * 2 + 1] - jy_[i]) * DY[nd];
		double lat = std::fabs((horiz ? obst_[k * 2 + 1] : obst_[k * 2]) - nlane_[i]);
		if (e > -4.0 && e < 18.0 && lat < 1.8) return false;
	}
	int n = query(jx_[i] + DX[nd] * 9.0, jy_[i] + DY[nd] * 9.0, 5, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (j == i || alive_[j] == 0 || (kind_[j] != K_CAR && kind_[j] != K_PCAR)) continue;
		double e = (px_[j] - jx_[i]) * DX[nd] + (py_[j] - jy_[i]) * DY[nd];
		double lat = std::fabs((horiz ? py_[j] : px_[j]) - nlane_[i]);
		// one let in for the same exit and not there yet takes the room, unless it is on its way
		if (res_[j] >= 0 && jx_[j] == jx_[i] && jy_[j] == jy_[i] && ndir_[j] == nd &&
				(dir_[j] != nd || (e < 5.0 && v_[j] < 4.0))) {
			return false;
		}
		if (lat >= 1.8 || e <= -4.0 || e >= ROOM_M) continue;
		if (dir_[j] != nd ? e > 5.0 : v_[j] < (e < 13.0 ? 4.0 : 3.0)) return false;
	}
	return true;
}

// The street out of the junction in direction d ends (the city's edge) before the next junction:
// few cars turn into it, or it fills up with cars that turn back.
bool CityCore::cross_blind(double icx, double icy, int d) const {
	for (int k = 2; k < 18; k++) {
		int t = tile_at(icx + DX[d] * 8.0 * k, icy + DY[d] * 8.0 * k);
		if (t == T_INTER) return false;
		if (t == T_VOID) return true;
	}
	return false;
}

// A car whose way crosses this one's is in the junction, or has waited longer for it and has room.
bool CityCore::cross_taken(const Car &c) {
	if (city_spell_) return jam_taken(c);
	int i = c.i;
	int jt = floori(jy_[i] / 8.0) * TW + floori(jx_[i] / 8.0);
	int n = query(jx_[i], jy_[i], 7, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (j == i || alive_[j] == 0 || (kind_[j] != K_CAR && kind_[j] != K_PCAR)) continue;
		if (ndir_[j] < 0 || jx_[j] != jx_[i] || jy_[j] != jy_[i]) continue;
		if (cross_apart(c.d, ndir_[i], (int)t1_[j], ndir_[j])) continue;
		double out = (px_[j] - jx_[j]) * DX[dir_[j]] + (py_[j] - jy_[j]) * DY[dir_[j]];
		if (dir_[j] == ndir_[j] && out > CLEAR_M) continue;
		if (res_[j] == jt) return true;
		if (res_[j] < 0 && sx_[j] == 0.0 && t2_[j] > maxf(t2_[i], TURN_S)) return true;
	}
	return false;
}

// The quarters of the junction a way uses, as bits round it (south-west, south-east, north-east,
// north-west): the first it enters, then one more each for straight, left and back.
int CityCore::cross_quarters(int a, int n) {
	int turn = (n - a + 4) % 4;  // 1 right, 0 straight, 3 left, 2 back
	int count = turn == 1 ? 1 : (turn == 0 ? 2 : (turn == 3 ? 3 : 4));
	int bits = 0;
	for (int k = 0; k < count; k++) bits |= 1 << ((4 - a + k) % 4);
	return bits;
}

// Ways (from a to n) and (from b to m) never cross: the same lane, or no quarter shared.
bool CityCore::cross_apart(int a, int n, int b, int m) {
	return a == b || (cross_quarters(a, n) & cross_quarters(b, m)) == 0;
}

}  // namespace gtai::sim
