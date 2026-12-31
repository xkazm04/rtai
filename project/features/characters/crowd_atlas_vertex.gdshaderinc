// The baked crowd (CrowdAtlas): a MultiMeshInstance2D draws one quad per person; the instance's
// custom.x is its atlas cell (look * 25 + clip first + frame). The cell picks a tile of the
// cols x rows atlas. COLOR carries the instance tint (a hit flash, the dead's teal plate).
//
// n10 world: the lying cells (the DEATH clip past its mid-fall frame) turn to StreetDeadHeading's
// few screen headings, as the near dead do: the sim's heading is the blow, the cell's head is its
// +y, the look picks the pose. Off (snap_dead false, the default) for every other user of this
// shader, the traffic atlas among them.

// Traffic uses the identity defaults. People also pass their slot + 1 in custom.y.
uniform int cols = 25;
uniform int rows = 8;
uniform bool snap_dead = false;
uniform bool drawn_fall = false;
uniform bool slot_sizes = false;
uniform vec2 standing_shift = vec2(0.0);
uniform vec2 fall_shift = vec2(0.0);
uniform float ground_k = 1.0;
uniform float fall_x = 1.0;
uniform float body_scales[512];
uniform float head_even[8];
uniform float head_odd[8];
// n45 (ShieldTrue): one bit a slot, who really carries a riot shield; the rest of its row is patrol.
uniform bool shields_true = false;
uniform int riot_slots[16];

#include "crowd_upright_vertex.gdshaderinc"

const float DEAD_FROM = 20.0;  // CrowdAtlas.CLIP_FIRST[DEATH] + 1: the drawn corpse cells
const float DEAD_TO = 22.0;
const float PATROL_ROW = 5.0;
const float RIOT_ROW = 6.0;
const float POSES = 5.0;  // StreetDeadPlan.POSES
const float ACROSS_POSE = 4.0;  // StreetDeadHeading.ACROSS_POSE

vec2 laid(vec2 v, vec2 blow, float pose) {
	float at = atan(blow.y, blow.x);
	int octant = int(mod(round(at / (PI * 0.25)), 8.0));
	bool odd = mod(pose, 2.0) > 0.5;
	float want = radians(odd ? head_odd[octant] : head_even[octant]);
	vec2 p = v;
	if (abs(pose - ACROSS_POSE) < 0.5) {
		want = blow.x >= 0.0 ? 0.0 : PI;
		p.x = blow.x >= 0.0 ? p.x : -p.x;  // mirrored for its side, never upside down
	}
	float d = want - (at + PI * 0.5);
	return vec2(cos(d) * p.x - sin(d) * p.y, sin(d) * p.x + cos(d) * p.y);
}

// A drawn fall lies on StreetDeadHeading's screen headings, mirrored for a blow to the left.
vec2 laid_drawn(vec2 v, vec2 blow) {
	float at = atan(blow.y, blow.x);
	float heading = radians(head_even[int(mod(round(at / (PI * 0.25)), 8.0))]);
	vec2 p = v;
	if (blow.x < 0.0) {
		p.x = -p.x;
		heading -= PI;
	}
	return up_turned(p, heading - at);
}

// n45: CrowdUpright's atlas: every card turned back upright, as the near people's are.
void stand(inout vec2 vertex, inout vec2 uv, inout vec4 color, vec2 along, float c, float r, float bits) {
	int person = up_person(r, bits);
	float at = atan(along.y, along.x);
	int octant = int(mod(round(at / (PI * 0.25)), 8.0));
	vec2 px;
	if (c >= 17.0 && c <= DEAD_TO) {
		int tile = up_fallen(c, octant);
		float n = float(person) * UP_FALLS + float(tile);
		px = vec2(mod(n, UP_FALL_COLS), floor(n / UP_FALL_COLS)) * up_fall_tile + vec2(0.0, up_fall_row);
		vec2 feet = up_fall_feet[tile] + (c < 18.5 ? up_thrown : vec2(0.0));
		vertex = (uv * up_fall_tile - feet) / vec2(fall_x, ground_k) / UP_CELL;
		uv = (px + uv * up_fall_tile) / up_size;
	} else {
		px = vec2(UP_FACING[octant] * 5.0 + up_pose(c), float(person)) * up_tile;
		vertex = (uv * up_tile - up_feet) / vec2(1.0, ground_k) / UP_CELL;
		uv = (px + uv * up_tile) / up_size;
		color.rgb *= up_value(bits, person);
	}
	vertex *= up_build(bits, person);
	vertex.x *= UP_SIDE[octant];
	vertex = up_turned(vertex, -at);
}

// The atlas of the figures seen from straight above, turned as the sim turned them.
void turn(inout vec2 vertex, inout vec2 uv, float c, float r) {
	bool fall = c >= DEAD_FROM - 1.0 && c <= DEAD_TO;
	vertex += fall ? fall_shift : standing_shift;
	if (fall) {
		vertex.x /= fall_x;
	}
	if (!fall || drawn_fall || !snap_dead) {
		vertex.y /= ground_k;
	}
	uv = (uv + vec2(c, r)) / vec2(float(cols), float(rows));
}

void vertex() {
	float cell = floor(INSTANCE_CUSTOM.x + 0.5);
	float c = mod(cell, float(cols));
	float r = floor(cell / float(cols));
	int slot = int(INSTANCE_CUSTOM.y) - 1;
	if (shields_true && r == RIOT_ROW && slot >= 0 && slot < 512 && INSTANCE_CUSTOM.z < 0.5) {
		r = ((riot_slots[slot / 32] >> (slot % 32)) & 1) == 1 ? RIOT_ROW : PATROL_ROW;
	}
	float size = upright ? UP_NOBODY : 1.0;
	if ((slot_sizes || upright) && slot >= 0 && slot < body_scales.length()) {
		size = body_scales[slot];
	}
	vec2 along = normalize(MODEL_MATRIX[0].xy);
	if (upright) {
		stand(VERTEX, UV, COLOR, along, c, r, size);
	} else {
		turn(VERTEX, UV, c, r);
		VERTEX *= size;
		if (snap_dead && !drawn_fall && c >= DEAD_FROM && c <= DEAD_TO) {
			VERTEX = laid(VERTEX, along, mod(r, POSES));
		} else if (drawn_fall && c >= DEAD_FROM && c <= DEAD_TO) {
			VERTEX = laid_drawn(VERTEX, along);
		}
	}
#ifdef UP_KEYLINE
	up_modulate = COLOR;
#endif
}
