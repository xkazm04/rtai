// The bubble sim core (NAT-01, NAT-03): plain C++17, no godot types, so it builds and tests
// standalone. The GDScript reference (project/features/city/sim/) is the same algorithm,
// operation for operation: doubles, + - * / sqrt floor fabs only, one 32-bit LCG (NAT-07), so
// the parity gate compares exact state. Struct-of-arrays slots; member functions are split over
// the TUs named beside each group.
#pragma once

#include <cstdint>
#include <vector>

#include "sim_constants.h"

namespace gtai::sim {

// The view feed's scan (CityFxFeed.observe), no sim state: walks the actor records of a snapshot()
// and writes out[0] = the offset the projectile records start at, out[1..] = the offset of every
// person record (ped or cop) whose dead flag differs from dead[slot]. dead_n = dead's length.
void scan_dead_flips(const double *snap, int64_t n, const uint8_t *dead, int64_t dead_n,
		std::vector<int32_t> &out);

// The crowd occlusion's scan (CityCrowdOcclusion.candidates), no sim state: the offset of every
// person record whose feet (metres * px) lie in the half-open rect [x0, x1) x [y0, y1), in float32
// like the script's Vector2 and Rect2.has_point, so both pick the same records.
void scan_crowd_in_rect(const double *snap, int64_t n, float px, float x0, float y0, float x1,
		float y1, std::vector<int32_t> &out);

// One RigFeed row of a person record (CityFeedRows, the same rows as its script loop).
struct FeedRow {
	int32_t id;
	uint8_t kind, look, flags;
	float x, y, vx, vy, face, aim_x, aim_y;
};

// Single precision where the script's Vector2 is: the rows match its float32 arithmetic.
struct FeedRowsArgs {
	float focus_x, focus_y;
	double r2;  // metres squared, compared as the script does: a float32 distance against a double
	float aim_x, aim_y, px;
};

// The view feed's fill, no sim state: one row per ped or cop of a snapshot() within r2 of the focus.
void fill_feed_rows(const double *snap, int64_t n, const uint8_t *variants, int64_t variants_n,
		const FeedRowsArgs &a, std::vector<FeedRow> &out);

class CityCore {
public:
	CityCore();

	// world.cpp
	void init(int64_t seed);
	void set_radii(double ra, double rb, double riot);
	void stamp_chunk(int cx, int cy, const uint8_t *tile_codes, const uint8_t *cell_codes);
	void clear_chunk(int cx, int cy);
	int cell_at(double x, double y) const;
	int tile_at(double x, double y) const;
	// One tick of the flying blood drops (BloodFlight, view only: cells are read, nothing is written).
	// pos and vel are interleaved x, y in float32 like the script's Vector2; `out` gets
	// slot * 2 + (0 wall, 1 land) in slot order, the drop's life set to 0 in both cases.
	void step_blood_drops(float *pos, float *vel, int32_t *life, int64_t n, float drag, double land,
			double px, std::vector<int32_t> &out) const;

	// spawn.cpp. spec: SP_LEN doubles laid out by SP_KIND..SP_DIR.
	int spawn(const double *spec);
	void set_riot_centre(int i, double x, double y);
	void kill(int i);
	void fire(double x, double y, double vx, double vy, double ttl);
	// A car hit person i at (vx, vy) m/s: lethal = dead (body slides along the hit), else a
	// knockdown (shoved 1 m along the hit, then flees 3 s). Called by the vehicles feature only.
	void strike(int i, double vx, double vy, bool lethal);
	// A bang at (x, y) outside the sim (the arena's gunfire on the city block): every walking
	// pedestrian within 9 m flees from it for 2.5-4.5 s (one rnd() each). projectiles.cpp.
	void scare(double x, double y);
	// Points outside the sim (the vehicles feature's cars: three hull circles each) that traffic
	// brakes for like a car ahead. xy holds n (x, y) pairs, capped at OBST_MAX; a sim input set
	// before step() and kept until the next call.
	void set_obstacles(const double *xy, int n) {
		obst_n_ = n < 0 ? 0 : (n > OBST_MAX ? OBST_MAX : n);
		for (int k = 0; k < obst_n_ * 2; k++) obst_[k] = xy[k];
	}

	// Heat (n18 police): the game's wanted level and the point a cop last saw Rivet, a sim input
	// set before step() and kept until the next call. -1 (the default, every boot that never
	// calls it) keeps the pre-n18 police: every cop pursues the step's target.
	void set_heat(int level, double x, double y) {
		heat_level_ = level < -1 ? -1 : (level > 3 ? 3 : level);
		heat_x_ = x;
		heat_y_ = y;
	}
	int heat_level() const { return heat_level_; }
	// n45 tidy traffic (car_tidy.cpp, car_cross.cpp): 0 = before (init's value), 1 = on.
	void set_traffic(int mode) { tidy_ = mode == 1; }
	// n45 free spot (car_crew.cpp): 1 = a stuck car leaves only out of the picture and a police
	// car's crew gets out at its doors, one after the other; 0 = before (init's value).
	void set_free_spot(int mode) { free_spot_ = mode == 1; }
	// n45 swing back (car_back.cpp), over the tidy traffic: 0 = before (init's value), 1 = on.
	void set_swing_back(int mode) { swing_back_ = mode == 1; }
	// n45 city spell (people_aside.cpp, people_look.cpp): 0 = before (init's value), 1 = walkers make way.
	void set_city_spell(int mode) { city_spell_ = mode == 1; }
	// n45 in picture: the ground the player sees, from the step's target; an engaged cop begins to
	// fire only from inside it. A sim input kept until the next call; x1 <= x0 = no rule (init's).
	void set_shown(double x0, double y0, double x1, double y1) {
		shown_[0] = x0;
		shown_[1] = y0;
		shown_[2] = x1;
		shown_[3] = y1;
	}
	// Officer i, just spawned in a car, walks to (x, y) before anything else (M_OUT); `late` s of
	// his first round's delay are already over. car_crew.cpp.
	void get_out(int i, double x, double y, double late);
	// The heat ladder's tune (PT_LEN doubles, PT_FOOT0..PT_WALK_V; data/tables/heat.json `city`),
	// a sim input kept across init(). police.cpp.
	void set_police(const double *tune, int n);

	// step.cpp
	void step(double dt, double camx, double camy, double tgx, double tgy);

	// render.cpp. clips: CLIP_VARIANTS * CLIPS * 3 ints [start count fps]. bufs: RL_COUNT
	// buffers sized CAP (PCAP for bullets) * RL_STRIDE floats; counts receives the instances.
	void set_clips(const int32_t *clip_table, int n);
	// Render only (never sim state): actors drawn by a full cutout rig skip their atlas body;
	// the person quad's world-px size matches the baked crowd atlas cell.
	void set_rig_slots(const int32_t *slots, int n);
	void set_contact_hips(float ped, float cop) { ped_hip_ = ped; cop_hip_ = cop; }
	void set_person_px(float px) { person_px_ = px; }
	uint8_t variant_of(int i) const { return (i >= 0 && i < CAP) ? variant_[i] : 0; }
	// Render only: a car's state for the view's atlas pick (custom.y: 0 intact, 1 d1, 2 d2,
	// 3 hijacked, 4 wreck); reset when the slot spawns again.
	void set_car_state(int i, int state) {
		if (i >= 0 && i < CAP) cstate_[i] = (uint8_t)state;
	}
	void fill_render(double vx0, double vy0, double vx1, double vy1, float *const *bufs,
			int32_t *counts) const;

	// snapshot.cpp
	std::vector<double> snapshot() const;

	// body.cpp: the player body (BD_LEN doubles, BD_X..BD_FLEE) and the result of the last step
	// (BR_X, BR_Y, BR_N, BR_HIT, BR_HHX, BR_HHY, then BR_STRIDE doubles per knockdown: slot, x, y).
	void set_body(const double *spec);
	std::vector<double> body_result() const;

	// flow.cpp: the police flow field (WLD-09). Distance in cells to the target, or -1.
	int flow_dist(double x, double y) const;
	bool flow_dir(double x, double y, double &dx, double &dy) const;
	// flow.cpp: line of sight on the cell map (every cell strictly between the ends walkable).
	bool sight(double x0, double y0, double x1, double y1) const;
	// flow.cpp: a live foot cop within r of (x, y) with sight to it (CityHeat's per-tick question).
	bool cop_sees(double x, double y, double r) const;
	const int32_t *flow_stats() const { return ff_stats_; }
	const int32_t *counters() const { return counters_; }

private:
	double ra_ = 80.0, rb_ = 160.0, riot_r_ = 14.0, time_ = 0.0;
	uint32_t rs_ = 1;
	double dir16x_[16] = {}, dir16y_[16] = {};

	uint8_t alive_[CAP], kind_[CAP], tier_[CAP], mode_[CAP], variant_[CAP], flags_[CAP];
	double px_[CAP], py_[CAP], hx_[CAP], hy_[CAP], v_[CAP], vmax_[CAP], phase_[CAP];
	double t1_[CAP], t2_[CAP], sx_[CAP], sy_[CAP], lane_[CAP], nlane_[CAP];
	double jx_[CAP], jy_[CAP], stuck_[CAP];
	int32_t dir_[CAP], ndir_[CAP], res_[CAP];
	uint8_t qalive_[PCAP];
	double qx_[PCAP], qy_[PCAP], qvx_[PCAP], qvy_[PCAP], qt_[PCAP];

	std::vector<uint8_t> tiles_, cells_;
	std::vector<int32_t> owner_;
	int32_t hcount_[HW * HW], hstart_[HW * HW], hitems_[CAP];
	int32_t htouched_[CAP];  // cells occupied at the last build_hash, first met first
	int htouched_n_ = -1;  // -1: hcount_ never cleared yet
	int hgx_ = 0, hgy_ = 0;
	int32_t counters_[CN_COUNT] = {};
	double obst_[OBST_MAX * 2] = {};
	int obst_n_ = 0;
	std::vector<int32_t> clips_;
	uint8_t rigged_[CAP] = {};
	uint8_t cstate_[CAP] = {};
	float ped_hip_ = 0.0f, cop_hip_ = 0.0f;
	float person_px_ = 122.88f;

	// flow field (flow.cpp); map_version_ bumps on every stamp / clear (world.cpp)
	std::vector<uint16_t> ff_dist_;
	std::vector<int32_t> ff_queue_;
	int ff_ox_ = 0, ff_oy_ = 0, ff_tx_ = 0, ff_ty_ = 0;
	bool ff_valid_ = false;
	uint32_t map_version_ = 0, ff_map_version_ = 0;
	int64_t ff_ticks_ = 0;
	int32_t ff_stats_[FS_LEN] = {};
	int heat_level_ = -1;
	bool tidy_ = false;
	bool free_spot_ = false;
	bool swing_back_ = false;
	bool city_spell_ = false;
	double shown_[4] = {0.0, 0.0, 0.0, 0.0};
	double camx_ = 0.0, camy_ = 0.0;  // the bubble's centre of this step
	uint8_t crew_[CAP];  // officers still in a parked police car (sy_: s to the next one)
	double heat_x_ = 0.0, heat_y_ = 0.0;
	// n18 living police (police.cpp): the ladder's tune and the search at the last-seen point
	double pol_[PT_LEN] = {0.0, 3.0, 4.0, 6.0, 10.0, 3.0, 1.4, 2.0, 12.0, 4.0, 4.0, 6.0, 8.0};
	int pol_cx_ = 0, pol_cy_ = 0, pol_level_ = -1;
	double pol_search_ = 0.0;
	bool pol_done_ = false;

	double cx_ = 0.0, cy_ = 0.0;  // contact scratch position (crowd / solid)
	double body_[BD_LEN] = {}, bx_ = 0.0, by_ = 0.0;  // the player body (body.cpp)
	std::vector<double> knocks_;
	double hit_[3] = {};  // n9: this step's car hit on the body (speed, heading x, heading y)
	int qbuf_[CAP];

	// Car state carried between the car_* phases of one step (car_route.cpp, car_drive.cpp).
	struct Car {
		int i;
		double x, y;
		int d;
		double ddx, ddy;
		bool is_p, waiting;
		double hhx, hhy, vv;
		double ln;  // lane line steered to this step (car_pass)
		bool bike;  // d9: a K_CAR with art ART_BIKE (smaller hull, lighter body)
		bool tidy, queued;  // n45: drives by car_tidy.cpp; stands behind another car
		double cap;  // n45: m/s it may do at a dead end while the oncoming lane is not free
		bool back;  // n45 swing back: on its way into its own, free lane
	};

	double rnd();                                     // world.cpp
	void tier_pass_one(int i, double camx, double camy);  // step.cpp
	void count();                                     // step.cpp
	void build_hash(double camx, double camy);        // hash.cpp
	int query(double x, double y, int r, int *out) const;  // hash.cpp
	void ped(int i, double dt);                       // people.cpp
	void ped_walk(int i, double x, double y, double &dx, double &dy, double &spd);
	void ped_yield(int i, double dt, double &dx, double &dy, double &spd);  // people_yield.cpp
	bool ped_car_ahead(int i, double dx, double dy);  // people_yield.cpp
	double ped_aside(int i, double x, double y, double dx, double dy, double spd);  // people_aside.cpp
	bool aside_free(double x, double y, double dx, double dy) const;  // people_aside.cpp
	int walk_run(double x, double y, double dx, double dy) const;  // people_look.cpp, as the next 4
	void ped_turn(double x, double y, double dx, double dy, double &ax, double &ay, double &bx, double &by) const;
	bool car_drives(int j) const;
	bool ped_may_cross(double x, double y);
	bool ped_car_comes(double x, double y, double dx, double dy);
	void ped_flee(int i, double dt, double x, double y, double &dx, double &dy);
	void ped_riot(int i, double dt, double x, double y, double &dx, double &dy);
	void cop(int i, double dt, double tgx, double tgy);
	void person_move(int i, double x, double y, double dx, double dy, double spd, double dt);
	void police_pass(double dt);                      // police.cpp
	void police_fill(int want);                       // police.cpp
	void police_release();                            // police.cpp
	double car_police_speed(const Car &c, double vdes) const;  // police.cpp (heat 2)
	void car_unload(const Car &c);                    // police.cpp (heat 2)
	bool in_picture(int i) const;                     // car_crew.cpp (n45 free spot)
	void crew_step(const Car &c, double dt);          // car_crew.cpp
	bool cop_out(int i, double dt);                   // car_crew.cpp
	void cop_heat(int i, double dt, double tgx, double tgy);  // police.cpp
	void cop_aim(int i, double dt, double tgx, double tgy);   // police.cpp (wk 04 AI-08)
	void cop_shot(int i, double x, double y, double ax, double ay);  // police.cpp
	bool cop_shown(double ox, double oy) const;  // police.cpp (set_shown)
	void cop_walk(int i, double dt);                  // police.cpp
	bool cop_search(int i, double x, double y, double &dx, double &dy, double &spd) const;
	void crowd(int i);                                // contact.cpp
	void solid(double r);                             // contact.cpp
	void body_push(int i, double pvx, double pvy);    // body.cpp
	void down(int i, double dt);                      // body.cpp
	void body_resolve();                              // body.cpp
	void body_cars();                                 // body.cpp (n9: cars vs the body)
	void car(int i, double dt, double tgx, double tgy);  // car_route.cpp
	void car_plan(Car &c, double tgx, double tgy);    // car_route.cpp
	int car_pick(const Car &c, double icx, double icy, double tgx, double tgy);
	int car_pursuit_pick(const int *cand, const bool *ok, double icx, double icy, double tgx,
			double tgy) const;
	void car_follow(Car &c);                          // car_route.cpp
	void car_reserve(Car &c);                         // car_route.cpp
	void car_pass(Car &c);                            // car_pass.cpp
	bool car_obst_in(const Car &c, double ln, double a, double b) const;
	bool car_lane_clear(const Car &c, double ln);
	void car_steer(Car &c, double dt);                // car_drive.cpp
	double car_desired_speed(const Car &c);           // car_drive.cpp
	void car_contacts(Car &c);                        // car_hit.cpp
	void car_hull(Car &c);                            // car_hit.cpp
	bool is_bike(int j) const { return kind_[j] == K_CAR && variant_[j] == ART_BIKE; }
	void car_push(Car &c, int j, double rx, double ry, double d2);  // car_hit.cpp
	double tidy_speed(Car &c);                        // car_tidy.cpp
	double tidy_behind(Car &c, int j);                // car_tidy.cpp
	void tidy_pass(Car &c);                           // car_tidy.cpp
	bool tidy_free(const Car &c, double ln, double a, double b);  // car_tidy.cpp
	bool back_out(int i, int d) const;                // car_back.cpp
	bool back_begin(Car &c);                          // car_back.cpp
	double back_aim(const Car &c) const;              // car_back.cpp
	double back_past(double was) const;               // car_back.cpp
	bool back_comes(const Car &c, int j) const;       // car_back.cpp
	double back_hold(const Car &c, int j) const;      // car_back.cpp
	double back_see(const Car &c, int j) const;       // car_back.cpp
	bool back_yield(const Car &c, double other);      // car_back.cpp
	double back_meet(const Car &c, int j, double al) const;  // car_back.cpp
	double back_lat(const Car &c, int j, double lane_half) const;  // car_back.cpp
	double tidy_ahead(const Car &c) const;            // car_cross.cpp
	bool tidy_turn_back(Car &c);                      // car_cross.cpp
	void cross_admit(Car &c, double dt);              // car_cross.cpp
	void cross_give_back(Car &c, double dist, double dt);  // car_cross.cpp
	bool cross_first(const Car &c, double dist);      // car_cross.cpp
	bool cross_room(const Car &c);                    // car_cross.cpp
	bool cross_taken(const Car &c);                   // car_cross.cpp
	static int cross_quarters(int a, int n);
	bool jam_edge(int i) const;                       // car_jam.cpp (n45 city jam)
	int jam_way(int j) const;
	bool jam_same(int i, int j) const;
	bool jam_shut(const Car &c);
	bool jam_behind(const Car &c);
	bool jam_taken(const Car &c);
	bool cross_blind(double icx, double icy, int d) const;  // car_cross.cpp
	static bool cross_apart(int a, int n, int b, int m);  // car_cross.cpp
	void projectiles(double dt);                      // projectiles.cpp
	bool projectile_sub(int k, double &x, double &y, double h);
	int frame_of(int i, int &cell) const;             // render.cpp
	bool police_alive() const;                        // flow.cpp
	int map_cell(int gx, int gy) const;               // flow.cpp
	void flow_update(double tgx, double tgy);         // flow.cpp
	void flow_build(int tx, int ty);                  // flow.cpp
	int local_dist(int lx, int ly) const;             // flow.cpp
};

}  // namespace gtai::sim
