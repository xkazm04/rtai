// World maps, init and the LCG (NAT-07: the same 32-bit LCG in both runtimes).
#include <cmath>
#include <cstring>

#include "city_core.h"
#include "sim_math.h"

namespace gtai::sim {

CityCore::CityCore() { init(1); }

void CityCore::init(int64_t seed) {
	rs_ = (uint32_t)(seed & 0xFFFFFFFF);
	for (int k = 0; k < 16; k++) {
		double ix = (double)DIR16I[k * 2], iy = (double)DIR16I[k * 2 + 1];
		double l = std::sqrt(ix * ix + iy * iy);
		dir16x_[k] = ix / l;
		dir16y_[k] = iy / l;
	}
	time_ = 0.0;
	obst_n_ = 0;
	std::memset(alive_, 0, sizeof(alive_));
	std::memset(kind_, 0, sizeof(kind_));
	std::memset(tier_, 0, sizeof(tier_));
	std::memset(mode_, 0, sizeof(mode_));
	std::memset(variant_, 0, sizeof(variant_));
	std::memset(flags_, 0, sizeof(flags_));
	std::memset(crew_, 0, sizeof(crew_));
	for (int i = 0; i < CAP; i++) {
		px_[i] = py_[i] = hx_[i] = hy_[i] = v_[i] = vmax_[i] = phase_[i] = 0.0;
		t1_[i] = t2_[i] = sx_[i] = sy_[i] = lane_[i] = nlane_[i] = 0.0;
		jx_[i] = jy_[i] = stuck_[i] = 0.0;
		dir_[i] = ndir_[i] = res_[i] = -1;
	}
	std::memset(qalive_, 0, sizeof(qalive_));
	for (int k = 0; k < PCAP; k++) qx_[k] = qy_[k] = qvx_[k] = qvy_[k] = qt_[k] = 0.0;
	tiles_.assign((size_t)TW * TW, 0);
	cells_.assign((size_t)W * W, 0);
	owner_.assign((size_t)TW * TW, 0);
	std::memset(counters_, 0, sizeof(counters_));
	ff_dist_.assign((size_t)FF_W * FF_W, (uint16_t)FF_UNREACHED);
	ff_queue_.assign((size_t)FF_W * FF_W, 0);
	ff_valid_ = false;
	ff_ox_ = ff_oy_ = ff_tx_ = ff_ty_ = 0;
	map_version_ = ff_map_version_ = 0;
	ff_ticks_ = 0;
	heat_level_ = -1;
	tidy_ = false;
	swing_back_ = false;
	city_spell_ = false;
	std::memset(shown_, 0, sizeof(shown_));
	free_spot_ = false;
	heat_x_ = heat_y_ = 0.0;
	pol_cx_ = pol_cy_ = 0;
	pol_level_ = -1;
	pol_search_ = 0.0;
	pol_done_ = false;
	std::memset(ff_stats_, 0, sizeof(ff_stats_));
}

void CityCore::set_radii(double ra, double rb, double riot) {
	ra_ = ra;
	rb_ = rb;
	riot_r_ = riot;
}

double CityCore::rnd() {
	rs_ = rs_ * (uint32_t)LCG_MUL + (uint32_t)LCG_ADD;
	return (double)(rs_ >> 8) / 16777216.0;
}

void CityCore::stamp_chunk(int cx, int cy, const uint8_t *tile_codes, const uint8_t *cell_codes) {
	map_version_ += 1;
	for (int ly = 0; ly < CHUNK_TILES; ly++) {
		size_t row = (size_t)(cy * CHUNK_TILES + ly) * TW + (size_t)cx * CHUNK_TILES;
		std::memcpy(&tiles_[row], tile_codes + ly * CHUNK_TILES, CHUNK_TILES);
	}
	size_t base = (size_t)cy * CHUNK_CELLS * W + (size_t)cx * CHUNK_CELLS;
	for (int ly = 0; ly < CHUNK_CELLS; ly++)
		std::memcpy(&cells_[base + (size_t)ly * W], cell_codes + ly * CHUNK_CELLS, CHUNK_CELLS);
}

void CityCore::clear_chunk(int cx, int cy) {
	map_version_ += 1;
	for (int ly = 0; ly < CHUNK_TILES; ly++) {
		size_t row = (size_t)(cy * CHUNK_TILES + ly) * TW + (size_t)cx * CHUNK_TILES;
		std::memset(&tiles_[row], 0, CHUNK_TILES);
	}
	size_t base = (size_t)cy * CHUNK_CELLS * W + (size_t)cx * CHUNK_CELLS;
	for (int ly = 0; ly < CHUNK_CELLS; ly++)
		std::memset(&cells_[base + (size_t)ly * W], 0, CHUNK_CELLS);
}

int CityCore::cell_at(double x, double y) const {
	int ix = floori(x), iy = floori(y);
	if (ix < 0 || iy < 0 || ix >= W || iy >= W) return 0;
	return cells_[(size_t)iy * W + ix];
}

// BloodFlight.step_script in C++, float32 like the script's Vector2: a wall ahead keeps the drop
// where it is and reports it (a drop with no velocity never hits one: BloodMarks.wall_normal is
// zero then); a free drop moves, slows, ages, and reports a landing.
void CityCore::step_blood_drops(float *pos, float *vel, int32_t *life, int64_t n, float drag,
		double land, double px, std::vector<int32_t> &out) const {
	out.clear();
	for (int64_t i = 0; i < n; i++) {
		if (life[i] <= 0) continue;
		const float vx = vel[2 * i], vy = vel[2 * i + 1];
		const float qx = pos[2 * i] + vx, qy = pos[2 * i + 1] + vy;
		const int c = cell_at((double)qx / px, (double)qy / px);
		if ((c == C_BUILD || c == C_PROP) && (vx != 0.0f || vy != 0.0f)) {
			life[i] = 0;
			out.push_back((int32_t)(i * 2));
			continue;
		}
		const float nx = vx * drag, ny = vy * drag;
		pos[2 * i] = qx, pos[2 * i + 1] = qy;
		vel[2 * i] = nx, vel[2 * i + 1] = ny;
		life[i] -= 1;
		if (life[i] <= 0 || (double)std::sqrt(nx * nx + ny * ny) < land) {
			life[i] = 0;
			out.push_back((int32_t)(i * 2 + 1));
		}
	}
}

int CityCore::tile_at(double x, double y) const {
	int ix = floori(x / 8.0), iy = floori(y / 8.0);
	if (ix < 0 || iy < 0 || ix >= TW || iy >= TW) return 0;
	return tiles_[(size_t)iy * TW + ix];
}

}  // namespace gtai::sim
