shader_type canvas_item;
render_mode unshaded;

// The press in face metres. Two seconds from page to page. All moving parts,
// the broken reflection and the stroke of light share the same shaft.
uniform float cycle = 0.0;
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
	vec2 q = vec2(mod(p.x - feed, 1.46), p.y);
	if (q.x < 0.085 || q.y < 0.0 || q.y > 0.66) return INK;
	vec3 col = PAPER;
	if (q.x > 0.18 && q.x < 1.37) {
		if (q.y < 0.18 && q.y > 0.06) col = INK;
		if (q.y > 0.26 && q.y < 0.58 && (q.x < 0.6 || stripe(q.y, 0.135) < 0.035)) col = IRON;
	}
	return col;
}

vec3 machinery(vec2 p, float angle, float drop) {
	// High windows, backlit steam, cast-iron uprights and pipework.
	float x = p.x;
	float y = p.y;
	float u = abs(x - 9.5);
	vec3 col = mix(BRASS, LAMP_TONE, 0.82 - 0.11 * y);
	if (stripe(x - 0.4, 1.3) < 0.048 || stripe(y + 0.3, 0.82) < 0.048) col *= 0.68;
	if (y < 0.86 || y > 3.78) col = IRON;
	if (abs(y - 0.78) < 0.075 || abs(y - 0.55) < 0.04) col = INK;
	if (abs(y - 0.65) < 0.03) col = BRASS;
	if (stripe(u, 3.75) < 0.13) col = IRON;
	if (u > 3.12) {
		// Inking wheel left, delivery wheel right. Their pinions counter-rotate.
		float spin = angle * sign(x - 9.5);
		col = wheel(vec2(u - 6.05, y - 2.26), spin, col);
		col = wheel(vec2(u - 8.07, y - 2.32) * 2.5, -2.0 * spin, col);
		if (abs(y - 3.5) < 0.45) {
			col = x < 9.5 ? PAPER * 0.81 : stock(vec2(x, y - 3.17), 4.38 * cycle);
			if (abs(y - 3.5) > 0.34) col = INK;
		}
	} else {
		// Eccentric shaft, piston, platen, platen foot and bed.
		float bar = abs(u - 2.35);
		if (bar < 0.21) col = INK;
		if (bar < 0.08) col = BRASS;
		if (u < 0.47) col = INK;
		if (u < 0.33) col = IRON;
		if (u < 0.21 && u > 0.075) col = BRASS;
		float h = y - 1.6 - drop;
		if (u < 2.72 && h > -0.5 && h < 0.46) {
			col = INK;
			if (abs(h) < 0.28 && u < 2.53) col = stripe(x - h, 0.69) < 0.16 ? BRASS : IRON;
		}
		if (u < 2.07 && h > 0.46 && y < 3.29) col = LAMP_TONE;
		if (u < 2.75 && y > 3.24) col = INK;
		if (u < 2.17 && y > 3.23 && y < 3.4) col = PAPER;
		if (u < 2.58 && y > 3.56 && y < 3.72) col = IRON;
	}
	return col;
}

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
	float fade = 1.0 - smoothstep(0.2, 3.48, depth);
	float lit = step(0.15, stripe(x - 3.1, 6.2)) * (1.0 - smoothstep(8.7, 9.35, abs(x)));
	float gate = abs(x) > 3.0 ? 0.56 : 1.0 - 0.64 * drop;
	float hatch = step(0.08, stripe(x + depth, 0.21));
	float light = lit * fade * gate * (0.32 + hatch * 0.35) * night;
	float row = floor(depth * 13.0);
	float ripple = grit(vec2(row, floor(cycle * 12.0)));
	float xx = x + (ripple - 0.5) * 0.55;
	float pane = step(0.41, stripe(xx, 2.03));
	float broken = step(0.26, grit(vec2(row, floor(xx * 1.7)))) * step(0.23, fract(depth * 13.0));
	float glint = lit * broken * pane * wet * gate * (1.0 - smoothstep(1.1, 3.46, depth));
	return vec4(mix(LAMP_TONE, PAPER, wet), clamp(light + glint * 0.86, 0.0, 0.85));
}

void fragment() {
	vec2 p = UV * vec2(19.0, 8.0);
	float angle = cycle * TAU;
	float drop = 1.18 * smoothstep(0.24, 0.51, cycle) * (1.0 - smoothstep(0.62, 0.99, cycle));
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
}
