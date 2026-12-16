shader_type canvas_item;
render_mode unshaded;

// The press in face metres. One stroke about every 120 ticks. All moving parts,
// the broken reflection and the stroke of light share the same shaft.
uniform float cycle = 0.0;
uniform float snag = 3.0;
uniform bool reverse = false;
uniform float night = 0.0;
uniform float wet = 0.0;
const vec3 INK = vec3(0.094, 0.080, 0.103);
const vec3 IRON = vec3(0.260, 0.224, 0.211);
const vec3 PAPER = vec3(0.99, 0.916, 0.761);
const vec3 BRASS = vec3(0.708, 0.562, 0.338);
const vec3 LAMP_TONE = vec3(1.0, 0.815, 0.521);

float grit(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.11369, 0.13787));
	v += dot(v, v.yzx + 19.19);
	return fract((v.x + v.y) * v.z);
}

float stripe(float x, float pitch) {
	return abs(mod(x + pitch * 0.5, pitch) - pitch * 0.5);
}

// The opposite weight and pale inspection sector mark the turn of the
// shaft. Six spokes leave the press-room light showing through each gap.
vec3 wheel(vec2 p, float turn, bool pinion, vec3 base) {
	float r = length(p);
	if (r > 1.53) return base;
	vec2 spoke = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
	// Twelve cut teeth mesh with six on the input pinion. Each
	// meeting drops into the neighbouring gap on the opposite rim.
	if (r > 1.35) {
		float cut = cos(atan(spoke.y, spoke.x) * (pinion ? 6.0 : 12.0));
		if (pinion ? cut > -0.02 : cut < 0.02) return base;
	}
	float ray = min(abs(spoke.y), abs(abs(spoke.x) * 0.866 - abs(spoke.y) * 0.5));
	vec3 col = base;
	if (r > 1.16 || ray < 0.134 || r < 0.46) col = INK;
	if ((r > 1.22 && r < 1.41) || (r < 0.33 && r > 0.2)) col = IRON;
	if (r > 1.28 && r < 1.40 && p.y < 0.1) col = BRASS;
	if (!pinion && spoke.x < -0.49 && abs(spoke.y) < -spoke.x * 0.82) {
		col = abs(spoke.y) < -spoke.x * 0.48 && r < 1.23 ? PAPER : INK;
	}
	if (!pinion && length(spoke + vec2(0.93, 0.0)) < 0.18) col = INK;
	if (r < 0.13) col = PAPER;
	return col;
}

// Feed and folded sheets on the delivery belt.
vec3 stock(vec2 p, float feed) {
	vec2 q = vec2(mod(p.x - feed, 1.84), p.y);
	if (q.x < 0.16 || q.y < 0.0 || q.y > 0.73) return INK;
	if (q.x > 0.35 && q.x < 1.59 && abs(q.y - 0.19) < 0.068) return INK;
	if (q.x > 0.35 && q.x < 0.86 && abs(q.y - 0.48) < 0.102) return IRON;
	return PAPER;
}

#include "res://features/gauntlet/gauntlet_press_drive.gdshaderinc"

vec3 glass(vec2 p, vec3 col) {
	float x = p.x;
	float y = p.y;
	float u = abs(x - 9.5);
	// A few broad reflected streaks, cut by the window frames.
	float streak = stripe(x + y * 0.47, 5.85);
	if (streak < 0.31 || abs(streak - 0.52) < 0.055) col = mix(col, PAPER, 0.18);
	float post = abs(u - 3.1);
	if (post < 0.19 || u > 9.14 || y < 0.45 || y > 3.93) {
		col = INK;
		if (post < 0.09 || (u > 9.22 && u < 9.39)) col = IRON;
		if ((post < 0.09 || u > 9.19) && stripe(y - 0.44, 1.22) < 0.048) col = BRASS;
		if (abs(y - 0.22) < 0.095 || abs(y - 4.19) < 0.115) col = IRON;
		if (abs(y - 4.13) < 0.041 || abs(y - 0.17) < 0.042) col = BRASS;
	}
	if (abs(y - 0.94) < 0.05 || (abs(y - 3.01) < 0.044 && u > 3.0)) col = INK;
	return col;
}

vec4 spill(vec2 p, float drop) {
	if (wet <= 0.0 && night <= 0.0) return vec4(0.0);
	// A shutter shadow on paving and a broken column in the rain. The wall
	// crosses this pool later, occluding it without an extra mask pass.
	float depth = p.y - 4.5;
	float x = (p.x - 9.5) / (1.0 + depth * 0.13);
	float fade = 1.0 - smoothstep(1.6, 3.2, depth);
	float lit = step(0.15, stripe(x - 3.1, 6.2)) * (1.0 - smoothstep(8.7, 9.35, abs(x)));
	float gate = abs(x) > 3.0 ? 0.56 : 1.0 - 0.64 * drop;
	float hatch = step(0.08, stripe(x + depth, 0.57));
	float light = lit * fade * gate * (0.26 + hatch * 0.17) * night;
	float row = floor(depth * 6.0);
	// Keep the ragged edge, let a small continuous ripple slide through it.
	float ridge = (grit(vec2(row, 2.0)) - 0.5) * 0.48;
	float xx = x + ridge + sin(cycle * TAU + row * 1.59) * 0.082;
	float pane = step(0.19, stripe(xx, 2.03));
	float broken = step(0.26, grit(vec2(row, floor(xx * 1.7)))) * step(0.23, fract(depth * 6.0));
	float glint = lit * broken * pane * wet * gate * (1.0 - smoothstep(1.86, 3.46, depth));
	return vec4(mix(LAMP_TONE, PAPER, wet), clamp(light + glint, 0.0, 0.91));
}

// A corner catches in the last nip. The whole sheet peels into the light.
// Its shadow falls on the machine, then closes up as it hits the sill.
vec4 misfeed(vec2 p, vec4 base) {
	if (snag > 1.38 || p.x < 11.4 || p.y < 0.63) return base;
	float buckle = smoothstep(0.0, 0.19, snag) * (1.0 - smoothstep(0.22, 0.45, snag));
	float t = smoothstep(0.18, 0.83, snag);
	float slide = smoothstep(0.68, 1.08, snag);
	float lift = sin(t * PI);
	// The front corner catches the sill. The crease flattens under its
	// own weight before the page finally slips behind the parapet.
	float catch_sill = smoothstep(0.44, 0.79, snag) * (1.0 - smoothstep(1.13, 1.36, snag));
	vec2 at = vec2(16.32 - 0.30 * buckle - t * 1.5 - slide, 3.39 - 1.08 * buckle + t * 1.38 - 0.59 * catch_sill);
	float lip = smoothstep(0.60, 0.87, snag) * (1.0 - smoothstep(0.87, 1.14, snag));
	float twist = 0.40 * buckle + t * 3.32 - 0.23 * slide + 0.19 * lip;
	mat2 mat = mat2(vec2(cos(twist), sin(twist)), vec2(-sin(twist), cos(twist)));
	float turn = 0.48 * lift * sin(t * TAU) * sin(t * TAU);
	float height = (1.0 - turn) * (1.0 - 0.44 * slide);
	float fade = smoothstep(0.0, 0.065, snag) * (1.0 - smoothstep(1.05, 1.35, snag));
	vec2 shade = mat * (p - at - vec2(-0.49, 0.57) * (buckle + lift + 0.14 + 0.48 * lip));
	if (abs(shade.x) < 1.31 && abs(shade.y) < 0.89 * height) {
		base = mix(base, vec4(INK, 1.0), fade * 0.86);
	}
	vec2 q = mat * (p - at);
	q.y += buckle * (0.25 - abs(q.x) * 0.41);
	// Far edge springs off the damp sill and curls over itself.
	float crease = smoothstep(-0.02, 0.96, -q.x) * lip;
	q.y -= crease * 0.54;
	q.y /= height * (1.0 - crease * 0.25);
	float edge = max(abs(q.x) - 1.18, abs(q.y) - 0.77);
	if (edge > 0.092) return base;
	vec3 ink = edge > 0.0 ? INK : PAPER;
	if (q.x > -0.91 && q.x < 0.84 && abs(q.y + 0.45) < 0.084) ink = INK;
	if (q.x < -0.29 && q.x > -0.93 && abs(q.y - 0.14) < 0.23) ink = IRON;
	if (q.x + q.y > 1.34 && edge < 0.0) ink = BRASS;
	if (edge < 0.0 && crease > 0.1) ink = mix(ink, BRASS, crease * 0.42);
	// Ink runs uphill from the low corner while the sheet lies across
	// the wet gutter. On a dry street the page keeps its white face.
	float soaking = smoothstep(0.79, 1.22, snag);
	float grain = grit(floor(q * 24.0));
	float level = (q.y + q.x * 0.4) * 0.28 + 0.47 - grain * 0.14;
	float damp = smoothstep(level, level + 0.21, soaking) * wet;
	vec3 stained = mix(ink, mix(INK, IRON, grain * 0.58), damp);
	return mix(base, vec4(stained, 1.0), fade);
}

void fragment() {
	vec2 p = UV * vec2(19.0, 8.0);
	if (reverse) p.x = 19.0 - p.x;
	float angle = cycle * TAU - PI * 0.5;
	// Ease through the unloaded part, drive the stock down, and let the
	// rollers start after contact. Each impression completes one turn.
	angle -= 0.32 * sin(cycle * TAU);
	float drop = 0.59 * (1.0 + sin(angle));
	if (p.y < 4.5) {
		vec3 col = glass(p, machinery(p, angle, drop));
		// The lamp shade and the broad lit section of the moving beam.
		float hood = min(abs(p.x - 15.6), abs(p.x - 4.65));
		if (p.y > 0.39 && p.y < 0.92 && hood < 0.16 + 0.65 * p.y) {
			col = p.y < 0.74 ? INK : PAPER;
		}
		float dust = grit(floor(p * 21.0));
		float hatch = step(0.046, stripe(p.x + p.y * 0.88, 0.24));
		col *= 0.87 + dust * 0.16 + hatch * 0.065;
		if (dust < 0.023) col *= 0.56;
		COLOR = vec4(col * (0.82 + night * 0.18), 1.0);
	} else {
		COLOR = spill(p, drop);
	}
	COLOR = misfeed(p, COLOR);
}
