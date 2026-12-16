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
	if (link < 0.24 || pin < 0.32) col = INK;
	if (link < 0.18 || pin < 0.24) col = BRASS;
	if (link < 0.144 || pin < 0.17) col = PAPER;
	if (pin < 0.080) col = INK;
	return col;
}

vec3 feed_roller(vec2 p, float spin, vec3 base) {
	float radius = length(p);
	if (radius > 0.63) return base;
	float slit = abs(dot(p, vec2(cos(spin), sin(spin))));
	if (radius < 0.15) return PAPER;
	if (radius > 0.52 || slit < 0.080 || radius < 0.24) return INK;
	return dot(p, vec2(cos(spin), sin(spin))) > 0.0 ? PAPER : IRON;
}

vec3 machinery(vec2 p, float angle, float drop) {
	float x = p.x;
	float y = p.y;
	float u = abs(x - 9.5);
	vec3 col = mix(BRASS, PAPER, 0.84 - 0.12 * y);
	if (stripe(x - 0.4, 1.3) < 0.048 || stripe(y + 0.3, 0.82) < 0.048) col *= 0.76;
	if (y < 0.86 || y > 3.78) col = IRON;
	if (abs(y - 0.78) < 0.075 || abs(y - 0.55) < 0.04) col = INK;
	if (abs(y - 0.65) < 0.03) col = BRASS;
	if (stripe(u, 3.75) < 0.13) col = IRON;
	if (x < 6.4) {
		if (abs(x - 3.31) < 1.82 && y > 0.89 && y < 3.24) col = PAPER;
		if (abs(y - 3.49) < 0.49) col = abs(y - 3.49) < 0.31 ? PAPER * 0.84 : INK;
		col = wheel(p - vec2(3.28, 2.19), -angle, false, col);
		col = wheel((p - vec2(1.13, 2.19)) * 2.0, 2.0 * angle, true, col);
	} else if (x > 12.6) {
		// The folder slows while the platen is down, then catches up.
		float feed = smoothstep(0.0, 0.25, cycle) + 2.0 * smoothstep(0.61, 1.0, cycle);
		float spin = feed * TAU;
		if (abs(y - 3.35) < 0.54) col = stock(vec2(x, y - 2.99), 1.84 * feed);
		if (x > 15.39 && x < 17.32 && abs(y - 3.35) < 0.40 && snag < 0.31) {
			col = mix(col, INK, 1.0 - smoothstep(0.17, 0.31, snag));
		}
		for (int i = 0; i < 3; i++) {
			vec2 off = vec2(13.71 + float(i) * 1.52, 2.46);
			if (i == 2 && snag < 0.31) {
				float buckle = sin(snag / 0.31 * PI);
				spin -= buckle;
				off.y -= 0.39 * buckle;
			}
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
			if (abs(h) < 0.28 && u < 2.53) col = stripe(x - h, 1.04) < 0.21 ? PAPER : IRON;
			if (h > 0.21 && h < 0.39 && u < 2.53) col = PAPER;
		}
		if (u < 2.07 && h > 0.46 && y < 3.29) {
			float beam = smoothstep(0.57, 0.96, h);
			col = mix(IRON, PAPER, beam);
		}
		if (u < 2.75 && y > 3.24) col = INK;
		if (h > 0.02 && h < 0.26 && u < 2.50 && drop > 1.03) {
			col = mix(col, BRASS, smoothstep(1.03, 1.18, drop));
		}
		float stock_y = 3.27 - 0.32 * max(0.0, u - 1.9) * (1.0 - drop * 0.75);
		if (u < 2.55 && y > stock_y && y < stock_y + 0.26) col = PAPER;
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
