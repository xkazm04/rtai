// The crown wheel and platen connect at an offset pin on a real stroke.
// A stack of three nip rollers feeds the delivery side.
float axle(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0));
}

vec3 joint(vec2 p, vec2 a, vec2 b, vec3 base) {
	float link = axle(p, a, b);
	float pin = min(length(p - a), length(p - b));
	vec3 col = base;
	if (link < 0.21 || pin < 0.295) col = INK;
	if (link < 0.147 || pin < 0.22) col = BRASS;
	if (link < 0.105 || pin < 0.15) col = PAPER;
	if (pin < 0.080) col = INK;
	return col;
}

vec3 feed_roller(vec2 p, float spin, vec3 base) {
	float radius = length(p);
	if (radius > 0.57) return base;
	float slit = abs(dot(p, vec2(cos(spin), sin(spin))));
	if (radius < 0.15) return PAPER;
	if (radius > 0.48 || slit < 0.089 || radius < 0.25) return INK;
	return mix(BRASS, IRON, smoothstep(-0.2, 0.36, p.y));
}

vec3 machinery(vec2 p, float angle, float drop) {
	float x = p.x;
	float y = p.y;
	float u = abs(x - 9.5);
	vec3 col = mix(BRASS, LAMP_TONE, 0.91 - 0.11 * y);
	if (stripe(x - 0.4, 1.3) < 0.048 || stripe(y + 0.3, 0.82) < 0.048) col *= 0.76;
	if (y < 0.86 || y > 3.78) col = IRON;
	if (abs(y - 0.78) < 0.075 || abs(y - 0.55) < 0.04) col = INK;
	if (abs(y - 0.65) < 0.03) col = BRASS;
	if (stripe(u, 3.75) < 0.13) col = IRON;
	if (x < 6.4) {
		col = wheel(p - vec2(3.28, 2.19), -angle, col);
		col = wheel((p - vec2(1.26, 2.30)) * 2.6, 2.0 * angle, col);
		if (abs(y - 3.49) < 0.49) col = abs(y - 3.49) < 0.31 ? PAPER * 0.84 : INK;
	} else if (x > 12.6) {
		// The folder slows while the platen is down, then catches up.
		float feed = smoothstep(0.0, 0.25, cycle) + 2.0 * smoothstep(0.61, 1.0, cycle);
		float spin = feed * PI;
		if (abs(y - 3.35) < 0.54) col = stock(vec2(x, y - 2.99), 1.84 * feed);
		for (int i = 0; i < 3; i++) {
			vec2 off = vec2(13.71 + float(i) * 1.52, 2.46);
			col = feed_roller(p - off, spin, col);
			col = feed_roller((p - off + vec2(0.0, 0.95)) * 1.42, -spin, col);
		}
		if (abs(y - 1.98) < 0.12) col = y > 1.98 ? INK : PAPER;
	} else {
		// Guided platen, two pressure bars and a bed of fresh paper.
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
	if (x < 9.5) {
		// Both pins move on the same throw. The right pin traverses a
		// horizontal slot in the guided plate. The rod never stretches.
		vec2 crank = vec2(3.28, 2.19) + vec2(cos(angle), sin(angle)) * 0.59;
		float guide = axle(p, vec2(7.33, crank.y), vec2(8.82, crank.y));
		if (guide < 0.28) col = BRASS;
		if (guide < 0.19) col = INK;
		col = joint(p, crank, crank + vec2(4.79, 0.0), col);
	}
	return col;
}
