// CrowdUpright's half of the crowd's vertex stage: the far figure's card turned back upright, the
// facing read from the turn, the person from the slot. body_scales holds CrowdUpright.slot_bits.

#ifdef UP_KEYLINE
varying vec4 up_modulate;  // the vertex colour alone, for the keyline
#endif
uniform bool upright = false;
uniform int up_people[16];
uniform vec2 up_size = vec2(1.0);
uniform vec2 up_tile = vec2(1.0);
uniform vec2 up_fall_tile = vec2(1.0);
uniform vec2 up_feet = vec2(0.0);
uniform vec2 up_fall_feet[6];
uniform vec2 up_thrown = vec2(0.0);
uniform float up_fall_row = 0.0;
uniform vec2 up_spread = vec2(0.0);  // pedestrians, officers
uniform float up_tone = 0.0;

const float UP_CELL = 160.0;  // CrowdAtlas.CELL_PX: the quad's side in atlas px
const float UP_LEVELS = 1023.0;
const float UP_NOBODY = 524799.0;  // no slot: build and tone in the middle
const int UP_FIRST_COP = 9;
const float UP_FALLS = 6.0;
const float UP_FALL_COLS = 20.0;
// Per screen octant of the heading, as RigHeadCard.OCT_FRAME and OCT_FLIP.
const float UP_FACING[8] = {2.0, 1.0, 0.0, 1.0, 2.0, 3.0, 4.0, 3.0};
const float UP_SIDE[8] = {1.0, 1.0, 1.0, -1.0, -1.0, -1.0, 1.0, 1.0};

vec2 up_turned(vec2 v, float a) {
	return vec2(cos(a) * v.x - sin(a) * v.y, sin(a) * v.x + cos(a) * v.y);
}

// The atlas column of the native clip table (idle 0, walk 1-8, flee 9-16, down 17-18, dead 19-22,
// shoot 23-24) as this atlas' pose: 0 stands, 1-4 stride.
float up_pose(float c) {
	if (c < 1.0 || c > 16.0) {
		return 0.0;
	}
	return 1.0 + floor(mod(c - 1.0, 8.0) * 0.5);
}

int up_person(float look, float bits) {
	return up_people[int(look) * 2 + int(floor(bits / 1048576.0))];
}

float up_build(float bits, int person) {
	float spread = person >= UP_FIRST_COP ? up_spread.y : up_spread.x;
	return 1.0 + spread * (mod(bits, 1024.0) / UP_LEVELS * 2.0 - 1.0);
}

float up_value(float bits, int person) {
	float tone = mod(floor(bits / 1024.0), 1024.0) / UP_LEVELS * 2.0 - 1.0;
	return person >= UP_FIRST_COP ? 1.0 : 1.0 + up_tone * tone;
}

// The tile of the fallen for a column: he falls (one side view), then lies along the blow; a man
// knocked down lies face to the camera whatever hit him, as the near ones do.
int up_fallen(float c, int octant) {
	if (c > 18.5 && c < 19.5) {
		return 0;
	}
	return c < 19.0 ? 1 : 1 + int(UP_FACING[octant]);
}
