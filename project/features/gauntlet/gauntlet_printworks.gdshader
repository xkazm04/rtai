shader_type canvas_item;
render_mode unshaded;

// The press in face metres. One stroke every 120 to 140 ticks. All moving parts,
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

vec3 wheel(vec2 p, float turn, vec3 base) {
	float r = length(p);
	if (r > 1.47) return base;
	vec2 spoke = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
	float ray = min(min(abs(spoke.x), abs(spoke.y)), abs(abs(spoke.x) - abs(spoke.y)) * 0.707);
	vec3 col = base;
	if (r > 1.1 || ray < 0.095 || r < 0.43) col = INK;
	if ((r > 1.21 && r < 1.39) || (r < 0.35 && r > 0.18)) col = IRON;
	if ((r > 1.31 && r < 1.38 && p.y < 0.1) || (r < 0.34 && r > 0.27)) col = BRASS;
	if (r > 1.25 && r < 1.36 && ray < 0.065) col = INK;
	if (r < 0.115) col = PAPER;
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
	float ripple = grit(vec2(row, floor(cycle * 12.0)));
	float xx = x + (ripple - 0.5) * 0.55;
	float pane = step(0.19, stripe(xx, 2.03));
	float broken = step(0.26, grit(vec2(row, floor(xx * 1.7)))) * step(0.23, fract(depth * 6.0));
	float glint = lit * broken * pane * wet * gate * (1.0 - smoothstep(1.86, 3.46, depth));
	return vec4(mix(LAMP_TONE, PAPER, wet), clamp(light + glint * 1.0, 0.0, 0.91));
}

// The last stock buckles against the roller, opens like a loose
// broadsheet, and drops against the grate. A broad white fold survives
// the street print at normal zoom.
vec4 misfeed(vec2 p, vec4 base) {
	if (snag > 1.40 || p.x < 11.6 || p.y < 1.0) return base;
	float buckle = smoothstep(0.0, 0.19, snag) * (1.0 - smoothstep(0.19, 0.37, snag));
	float t = smoothstep(0.17, 0.76, snag);
	float slide = smoothstep(0.63, 1.08, snag);
	float flip = sin(t * PI);
	vec2 at = vec2(16.52 + 0.26 * buckle - t * 1.88 - slide, 3.32 - 0.84 * buckle + t * 1.68);
	float twist = 0.49 * buckle + t * 3.34 - 0.16 * slide;
	vec2 d = p - at;
	vec2 q = mat2(vec2(cos(twist), sin(twist)), vec2(-sin(twist), cos(twist))) * d;
	q.y += buckle * (0.32 - abs(q.x) * 0.64);
	q.y /= (1.0 - 0.72 * flip * sin(t * TAU) * sin(t * TAU)) * (1.0 - 0.50 * slide);
	float edge = max(abs(q.x) - 0.96, abs(q.y) - 0.61);
	if (edge > 0.06) return base;
	vec3 ink = edge > 0.0 ? INK : PAPER;
	if (q.x > -0.78 && q.x < 0.77) {
		if (abs(q.y + 0.37) < 0.075) ink = INK;
		if (q.x < -0.23 && abs(q.y - 0.13) < 0.23) ink = IRON;
		if (q.x >= 0.03 && abs(q.y - 0.09) < 0.045) ink = IRON;
	}
	if (q.x + q.y > 1.22) ink = BRASS;
	float fade = smoothstep(0.0, 0.065, snag) * (1.0 - smoothstep(1.0, 1.35, snag));
	return mix(base, vec4(ink, 1.0 - 0.36 * wet * slide), fade);
}

void fragment() {
	vec2 p = UV * vec2(19.0, 8.0);
	if (reverse) p.x = 19.0 - p.x;
	float angle = cycle * TAU - PI * 0.5;
	float drop = 0.59 * (1.0 + sin(angle));
	if (p.y < 4.5) {
		vec3 col = glass(p, machinery(p, angle, drop));
		float dust = grit(floor(p * 21.0));
		float hatch = step(0.046, stripe(p.x + p.y * 0.88, 0.19));
		col *= 0.87 + dust * 0.16 + hatch * 0.065;
		if (dust < 0.023) col *= 0.56;
		COLOR = vec4(col * (0.82 + night * 0.18), 1.0);
	} else {
		COLOR = spill(p, drop);
	}
	COLOR = misfeed(p, COLOR);
}
