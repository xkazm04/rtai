// People, part 3 (n45, set_city_spell(1)): a walker makes way before he touches. The crowd only
// pushes two people straight apart, so two who met on one line walked on the spot against each
// other. Who walks at another steps to his own right, or away from one who is not on his line, and
// goes on; round one who stands, or who is slower, and round Rivet when he stands. Mirrored by
// CitySimPeopleAside (GDScript reference sim); parity stays exact.
#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

namespace {
constexpr double LOOK_M = 2.6;
constexpr double WIDE_M = 0.75;   // across: nobody touches (the crowd parts at 0.7)
constexpr double LINE_M = 0.15;   // nearer than this to his line two are head-on
constexpr double SIDE_V = 0.7;
constexpr double FEEL_M = 0.6;    // the ground this far to the side has to be free
constexpr double WALK_V = 2.0;    // who is faster runs: he shoves
constexpr double STANDS_V = 0.5;
constexpr double CLOSING_V = 0.05;
}  // namespace

// How fast (m/s, + = his right) walker i at (x, y), going along (dx, dy) at spd, steps aside.
double CityCore::ped_aside(int i, double x, double y, double dx, double dy, double spd) {
	if (!city_spell_ || spd <= 0.0 || spd > WALK_V || mode_[i] != M_WALK) return 0.0;
	double near = LOOK_M, across = 0.0;
	int who = -1;
	bool meets = false;
	int n = query(x + dx * 1.3, y + dy * 1.3, 1, qbuf_);
	for (int q = 0; q < n; q++) {
		int j = qbuf_[q];
		if (j == i || alive_[j] == 0 || mode_[j] == M_DEAD) continue;
		if (kind_[j] != K_PED && kind_[j] != K_COP) continue;
		double rx = px_[j] - x, ry = py_[j] - y;
		double al = rx * dx + ry * dy, la = ry * dx - rx * dy;
		if (al <= 0.0 || al >= near || std::fabs(la) >= WIDE_M) continue;
		double his = (hx_[j] * dx + hy_[j] * dy) * v_[j];
		if (spd - his <= CLOSING_V) continue;
		near = al;
		across = la;
		who = j;
		meets = his < -STANDS_V;
	}
	double vx = body_[BD_VX], vy = body_[BD_VY];
	if (body_[BD_ON] != 0.0 && !(vx * vx + vy * vy > STANDS_V * STANDS_V)) {
		double rx = body_[BD_X] - x, ry = body_[BD_Y] - y;
		double al = rx * dx + ry * dy, la = ry * dx - rx * dy;
		if (!(al <= 0.0 || al >= near || std::fabs(la) >= body_[BD_R] + body_[BD_RP] + 0.05)) {
			across = la;
			who = CAP;
			meets = false;
		}
	}
	if (who == -1) return 0.0;
	bool right = aside_free(x, y, dx, dy), left = aside_free(x, y, -dx, -dy);
	if (across > LINE_M || across < -LINE_M) {
		if (across > 0.0) return left ? -SIDE_V : 0.0;
		return right ? SIDE_V : 0.0;
	}
	if (right) return SIDE_V;
	if (meets && aside_free(px_[who], py_[who], -dx, -dy)) return 0.0;  // he steps to his right
	return left ? -SIDE_V : 0.0;
}

// The ground to the right of (x, y), for one who goes along (dx, dy), and a step further on: the
// pavement for who is on it, whatever is not solid for who crosses.
bool CityCore::aside_free(double x, double y, double dx, double dy) const {
	double ax = x - dy * FEEL_M, ay = y + dx * FEEL_M;
	int a = cell_at(ax, ay), b = cell_at(ax + dx * FEEL_M, ay + dy * FEEL_M);
	if (b < C_LANE || b > C_WALK) return false;
	return cell_at(x, y) == C_WALK ? a == C_WALK : a >= C_LANE && a <= C_WALK;
}

}  // namespace gtai::sim
