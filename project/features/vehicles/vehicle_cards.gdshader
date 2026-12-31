shader_type canvas_item;
// n8 vehicles: the traffic card atlas (VehicleCards). One quad per car; the instance's custom.x
// is its cell (art id * cols + view), custom.y > 0.5 mirrors the cell about its centre (the three
// mirrored views), custom.z the wear (VehicleCards.wear: level 0 intact, 1 dented, 2 smashed,
// 3 burnt wreck, + 4 x a per-car seed). COLOR carries the tint and the blend weight (alpha).
// custom.z >= burn_bit (night n39, VehicleBurnLook: steps of burn_bit, burn_steps = the whole
// fuse): the share of its crash fuse the car has burned. A
// burn line crawls from the nose to the tail, charred ahead of it, and in the last quarter the
// unburnt paint flashes amber (3 Hz, the flash cap).
// The wear is painted in the card's own space (value noise on the cell UV): soot-dark dents in
// the print's ink, pale scratches, and for a wreck a burnt, desaturated body with dim embers.
// custom.z >= siren_bit (VehicleCards.SIREN): the light bar flashes, its blue and amber lenses
// (found by colour in the cell's top band, so the amber tail lamps never flash) lit in turn.
// custom.z >= soul_bit (VehicleCards.SOUL, a soul-hijacked car): the light paint turns the soul's
// teal (the flat print's teal plate), its shading kept; the ink, glass and tyres stay dark.

uniform int cols = 5;
uniform int rows = 9;
uniform vec3 ink = vec3(0.09, 0.075, 0.106);
uniform vec3 scratch = vec3(0.78, 0.76, 0.72);
uniform vec3 ember = vec3(1.0, 0.55, 0.12);
uniform float siren_bit = 256.0;
uniform float soul_bit = 512.0;
uniform vec3 soul_teal = vec3(0.12, 0.68, 0.63);
uniform float soul_k = 0.85;
uniform float soul_lo = 0.18;
uniform float siren_hz = 2.2;
uniform float lens_band = 0.45;
uniform float glow_px = 16.0;
uniform float glow_k = 0.9;
uniform float burn_span = 0.34;
uniform float burn_end = -0.2;
uniform vec3 char = vec3(0.3, 0.25, 0.24);
uniform float burn_bit = 1024.0;
uniform float burn_steps = 63.0;
// custom.w (n45, HisCar; 0 = the before): mark steps 0-7 (the paper line round Rivet's own car) + 8 x
// hurt steps 0-15 (the share of its hp a car has lost: the dents grow with it, the paint stays).
// The burn's step then rides in custom.y above the mirror flag, so the wear keeps its low bits.
uniform vec3 paper = vec3(0.949, 0.910, 0.835);
uniform float mark_px = 2.6;

varying vec2 local;
varying vec2 nose;
varying float level;
varying float seed;
varying float siren;
varying float soul;
varying float burn;
varying float mark;
varying float hurt;
varying float shown;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	return 0.55 * vnoise(p) + 0.3 * vnoise(p * 2.3) + 0.15 * vnoise(p * 5.1);
}

// 1 for a blue lens pixel, 2 for an amber one, 0 otherwise. The amber lens is the cutter's yellower
// amber (LAMP_DEG in tools/art/vehicle_cards.py), so r leads g by 0.12, not the sheet's 0.2.
float lens(vec3 c) {
	if (c.b > 0.6 && c.b > c.r + 0.3 && c.b > c.g + 0.2) {
		return 1.0;
	}
	return (c.r > 0.6 && c.r > c.g + 0.12 && c.g > c.r * 0.2 && c.b < c.r * 0.35) ? 2.0 : 0.0;
}

// A light-bar lens pixel lit (its half of the cycle: blue first, then amber) or dimmed.
vec3 flash(vec3 c, float phase) {
	float k = lens(c);
	if (k < 0.5) {
		return c;
	}
	bool blue = k < 1.5;
	bool lit = blue ? phase < 0.5 : phase >= 0.5;
	vec3 hot = blue ? vec3(0.55, 0.75, 1.0) : vec3(1.0, 0.86, 0.5);
	return lit ? mix(c, hot, 0.7) : c * 0.4;
}

void vertex() {
	float cell = floor(INSTANCE_CUSTOM.x + 0.5);
	float c = mod(cell, float(cols));
	float r = floor(cell / float(cols));
	vec2 uv = UV;
	float flags = floor(INSTANCE_CUSTOM.y + 0.5);
	bool mirrored = mod(flags, 2.0) > 0.5;
	if (mirrored) {
		uv.x = 1.0 - uv.x;
	}
	local = uv;
	// The drawn view's nose in the cell (column 0 nose to the camera = down, 2 = right, 4 = up;
	// columns 5-8 the in-betweens, 22.5 degrees past columns 0-3).
	float a = radians(c < 4.5 ? 90.0 - 45.0 * c : 67.5 - 45.0 * (c - 5.0));
	nose = vec2(cos(a) * (mirrored ? -1.0 : 1.0), sin(a));
	float w = floor(INSTANCE_CUSTOM.z + 0.5);
	burn = (floor(w / burn_bit) + floor(flags / 2.0)) / burn_steps;
	float above = floor(INSTANCE_CUSTOM.w + 0.5);
	mark = mod(above, 8.0) / 7.0;
	hurt = floor(above / 8.0) / 15.0;
	shown = COLOR.a;
	w = mod(w, burn_bit);
	soul = w >= soul_bit ? 1.0 : 0.0;
	w = mod(w, soul_bit);
	siren = w >= siren_bit ? 1.0 : 0.0;
	w = mod(w, siren_bit);
	level = mod(w, 4.0);
	seed = floor(w / 4.0);
	UV = (uv + vec2(c, r)) / vec2(float(cols), float(rows));
}

void fragment() {
	vec4 col = texture(TEXTURE, UV) * COLOR;
	if ((level > 0.5 || hurt > 0.0) && col.a > 0.0) {
		vec2 o = vec2(mod(seed * 7.31, 61.0), mod(seed * 3.17, 53.0));
		vec2 p = local - 0.5;
		// The crumple zone: 1 at the nose end of the body, 0 behind the middle.
		float front = clamp(dot(p, nose) * 4.0 + 0.2, 0.0, 1.0);
		float n = fbm(local * 30.0 + o);
		// Scratches run along the body (short streaks on the long axis).
		vec2 ax = vec2(dot(p, nose), dot(p, vec2(-nose.y, nose.x)));
		float s = vnoise(ax * vec2(16.0, 110.0) + o.yx);
		// level 1: dents at the nose; 2: deeper and spread, the paint dulled; 3: burnt out.
		float reach = level > 2.5 ? 1.0 : (level > 1.5 ? 0.45 : 0.0);
		float w = mix(front, 1.0, reach);
		float lo = level > 2.5 ? 0.44 : (level > 1.5 ? 0.5 : 0.56);
		float k = level > 2.5 ? 0.85 : (level > 1.5 ? 0.82 : 0.7);
		bool graded = hurt > 0.0 && level < 2.5;
		if (graded) {
			w = mix(front, 1.0, 0.5 * hurt * hurt);
			lo = mix(0.64, 0.53, hurt);
			k = mix(0.6, 0.74, hurt);
		}
		float grey = dot(col.rgb, vec3(0.299, 0.587, 0.114));
		float dull = level > 2.5 ? 0.85 : (level > 1.5 ? 0.3 : 0.0);
		float val = level > 2.5 ? 0.56 : (level > 1.5 ? 0.88 : 1.0);
		dull = graded ? 0.06 * hurt : dull;
		val = graded ? 1.0 - 0.06 * hurt : val;
		col.rgb = mix(col.rgb, vec3(grey), dull) * val;
		float dent = smoothstep(lo, lo + 0.07, n * (0.55 + 0.5 * w)) * k;
		col.rgb = mix(col.rgb, ink, dent);
		if (level < 2.5) {
			float bare = 1.0 - dent;
			col.rgb = mix(col.rgb, scratch, smoothstep(0.84, 0.88, s) * 0.6 * bare * w);
		} else {
			float e = smoothstep(0.78, 0.84, fbm(local * 40.0 + o.yx));
			col.rgb = mix(col.rgb, ember, e * 0.6);
		}
	}
	if (burn > 0.001 && col.a > 0.0) {
		vec2 bp = local - 0.5;
		float f = dot(bp, nose);
		float line = mix(burn_span, burn_end, burn) + (vnoise(local * 26.0 + seed) - 0.5) * 0.05;
		float charred = smoothstep(line - 0.004, line + 0.004, f);
		// behind the line the paint is char with live coals in it (they breathe), not a black card
		float breath = 0.75 + 0.25 * sin(TIME * 7.0 + seed);
		float coal = smoothstep(0.56, 0.66, fbm(local * 34.0 + seed)) * breath;
		col.rgb = mix(col.rgb, mix(char, ember, coal), charred * 0.78);
		float edge = 1.0 - smoothstep(0.0, 0.04, abs(f - line));
		col.rgb = mix(col.rgb, mix(ember, vec3(1.0, 0.93, 0.8), edge * edge), edge);
		if (burn > 0.75 && fract(TIME * 3.0) < 0.5) {
			col.rgb = mix(col.rgb, ember, 0.35 * (1.0 - charred));
		}
	}
	if (soul > 0.5) {
		float v = dot(col.rgb, vec3(0.299, 0.587, 0.114));
		col.rgb = mix(col.rgb, soul_teal * (0.55 + 0.6 * v), smoothstep(soul_lo, soul_lo + 0.25, v) * soul_k);
	}
	if (siren > 0.5 && local.y < lens_band) {
		// The lit lens's glow round it: 16 taps on two rings (TEXTURE is a stage built-in, so the
		// taps sit here, not in a function).
		float phase = fract(TIME * siren_hz + seed * 0.37);
		float want = phase < 0.5 ? 1.0 : 2.0;
		float hits = 0.0;
		for (int i = 0; i < 16; i++) {
			float a = float(i) * 0.785398 + (i < 8 ? 0.0 : 0.392699);
			vec2 o = vec2(cos(a), sin(a)) * TEXTURE_PIXEL_SIZE * glow_px * (i < 8 ? 0.5 : 1.0);
			vec4 t = texture(TEXTURE, UV + o);
			hits += (t.a > 0.5 && abs(lens(t.rgb) - want) < 0.5) ? 1.0 : 0.0;
		}
		vec3 hue = want < 1.5 ? vec3(0.45, 0.7, 1.0) : vec3(1.0, 0.75, 0.3);
		float g = min(hits / 3.0, 1.0) * glow_k;
		col.rgb = mix(flash(col.rgb, phase), hue, g * 0.6 * col.a);
		col.rgb = mix(hue, col.rgb, col.a);
		col.a = max(col.a, g * 0.7 * COLOR.a);
	}
	if (mark > 0.0) {
		vec2 d = fwidth(UV) * mark_px;
		float near = 0.0;
		for (int i = 0; i < 8; i++) {
			float a = float(i) * 0.785398;
			near = max(near, texture(TEXTURE, UV + vec2(cos(a), sin(a)) * d).a);
		}
		float line = smoothstep(0.35, 0.65, near) * (1.0 - smoothstep(0.35, 0.65, col.a));
		line *= 0.9 * mark * shown;
		col.rgb = mix(col.rgb, paper, line);
		col.a = max(col.a, line);
	}
	COLOR = col;
}
