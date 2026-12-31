// Cars, part 9 (n45 city jam, set_city_spell(1)): who stands in a junction and cannot leave shuts no
// more of it than he stands on, and nobody waits for a turn that cannot come. Two queues, nose to
// nose beside a parked car, each held the other's junction shut for ever: a car on its way to the left
// behind one that stood still, one half out of the junction with its whole way still its own, and
// one that had waited longest and could not go. Mirrored by CitySimCarJam.
#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

namespace {
constexpr double CLEAR_M = 6.5;  // car_cross.cpp: this far past the centre it is off the crossing lanes
constexpr double NOSE_M = 2.8;   // nearer to the centre its nose is out of the quarter it came in by
constexpr double TAIL_M = 2.0;   // this far past the centre it stands in its last quarter only
constexpr double TURN_S = 4.0;   // car_cross.cpp: waited this long, it is let in before later ones
constexpr double AHEAD_M = 8.0;  // a car standing this close ahead holds this one
constexpr double STILL = 0.3;    // m/s: it stands
constexpr double LANE_HALF_M = 1.8;
}  // namespace

// Car i is in the junction, but no farther than in the quarter it came in by.
bool CityCore::jam_edge(int i) const {
	if (!city_spell_ || dir_[i] != (int)t1_[i]) return false;
	double dist = (jx_[i] - px_[i]) * DX[dir_[i]] + (jy_[i] - py_[i]) * DY[dir_[i]];
	return dist < CLEAR_M && dist > NOSE_M;
}

// The quarters (cross_quarters' bits) car j keeps from others: its way while it is let in, the last
// quarter once its tail is there, the first while it stands at the edge without a turn.
int CityCore::jam_way(int j) const {
	int d = dir_[j], nd = ndir_[j];
	double out = (px_[j] - jx_[j]) * DX[d] + (py_[j] - jy_[j]) * DY[d];
	if (d == nd && out > CLEAR_M) return 0;
	if (res_[j] < 0) return jam_edge(j) ? 1 << ((4 - d) % 4) : 0;
	if (d == nd && out > TAIL_M) return 1 << ((5 - nd) % 4);
	return cross_quarters((int)t1_[j], nd);
}

// Car j is a car on its way over car i's junction.
bool CityCore::jam_same(int i, int j) const {
	if (j == i || alive_[j] == 0 || (kind_[j] != K_CAR && kind_[j] != K_PCAR)) return false;
	return ndir_[j] >= 0 && jx_[j] == jx_[i] && jy_[j] == jy_[i];
}

// This car cannot go whoever lets it: at the edge one stands right ahead of it, outside one stands in
// the junction across its way. Like a full exit: nobody waits for its turn, and from outside it takes
// another way in time.
bool CityCore::jam_shut(const Car &c) {
	int i = c.i;
	if (!city_spell_) return false;
	if (jam_edge(i)) return jam_behind(c);
	int mine = cross_quarters(c.d, ndir_[i]);
	int n = query(jx_[i], jy_[i], 2, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (!jam_same(i, j) || v_[j] >= STILL || (int)t1_[j] == c.d) continue;
		double dist = (jx_[j] - px_[j]) * DX[dir_[j]] + (jy_[j] - py_[j]) * DY[dir_[j]];
		if (dist < CLEAR_M && (jam_way(j) & mine) != 0) return true;
	}
	return false;
}

// A car stands right ahead of this one.
bool CityCore::jam_behind(const Car &c) {
	int n = query(c.x, c.y, 2, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (j == c.i || alive_[j] == 0 || (kind_[j] != K_CAR && kind_[j] != K_PCAR)) continue;
		double rx = px_[j] - c.x, ry = py_[j] - c.y;
		double al = rx * c.ddx + ry * c.ddy, lat = std::fabs(rx * c.ddy - ry * c.ddx);
		if (al > 0.0 && al < AHEAD_M && lat < LANE_HALF_M && v_[j] < STILL) return true;
	}
	return false;
}

// cross_taken with the switch on.
bool CityCore::jam_taken(const Car &c) {
	int i = c.i;
	bool edge = jam_edge(i);
	int mine = cross_quarters(c.d, ndir_[i]);
	int n = query(jx_[i], jy_[i], 7, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (!jam_same(i, j) || (int)t1_[j] == c.d) continue;
		if ((jam_way(j) & mine) != 0) return true;
		if (edge || res_[j] >= 0) continue;  // who is in it goes before those who wait outside
		if (sx_[j] != 0.0 || t2_[j] <= maxf(t2_[i], TURN_S)) continue;
		if ((cross_quarters((int)t1_[j], ndir_[j]) & mine) != 0) return true;
	}
	return false;
}

}  // namespace gtai::sim
