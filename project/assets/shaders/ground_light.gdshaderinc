// n39 gfx round 2: the 2D light model's lights as data for the passes that print them into the page
// (core/render/ground_light.gd): street_wear.gdshader draws each pool into the ground under the actors, and
// grade_ink.gdshader lifts the time-of-day grade inside the same shapes (light = the day page showing through
// the dusk). One row per live light: a = (x m, y m, radius m, strength), b = (heading rad, cone half-angle rad
// or 0, bands, rim), c = (ink rgb, packed alt ink). inv_x / inv_y / world_px are the including shader's own
// world lock (FRAGCOORD + world_px -> world px through the inverse canvas basis).
uniform int light_n = 0;
uniform vec4 light_a[40];
uniform vec4 light_b[40];
uniform vec4 light_c[40];
uniform float light_k = 1.5;        // gain on a light's strength (clamped at 1 per light)
uniform float light_hatch_px = 5.0; // the band-edge hatch period in screen px

// n40 gfx (--look-n40): on the soaked street a light mirrors instead of scattering. streak_on (0..1, StreetWear:
// how wet the street is, 0 = dry or n40 off) shrinks each pool on the road to 1 - wet_pool and lays a broken
// vertical streak below each radial light (toward the viewer). The wear pass prints the streak; the grade lifts
// inside the same shape so the streak keeps paper through the dusk.
uniform float streak_on = 0.0;
uniform float wet_pool = 0.95;
uniform float streak_len = 1.8;  // the streak's length, x the light's radius
uniform float streak_w = 0.14;   // its half-width at the light, x the radius
uniform float ripple_rows = 4.5; // the streak breaks into level dashes: rows per metre

float streak_hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// light i's streak at world metres m (0..1): a column running down from the light, narrowing, pen-wobbled and
// broken into level ripple dashes that thin out toward its foot. A narrow cone (a headlight) lays none.
float streak(int i, vec2 m) {
	vec4 a = light_a[i];
	if (light_b[i].y > 0.0 && light_b[i].y < 1.0) {
		return 0.0; // a narrow cone (a headlight) lights its beam; a wide fan (a shop's spill) streaks
	}
	vec2 d = (m - a.xy) / a.z;
	float u = d.y / streak_len;
	// cheap rejects first: most of the screen is beside or beyond every streak
	if (u < -0.06 || u > 1.0 || abs(d.x) > streak_w * 1.5 + 0.09) {
		return 0.0;
	}
	float rowc = m.y * ripple_rows;
	float row = floor(rowc);
	// each ripple row its own width and its own sideways slip, so the column breaks like water, not a ladder
	float wob = 0.04 * sin(m.y * 2.3 + float(i) * 1.7) + 0.09 * (streak_hash(vec2(row, float(i))) - 0.5);
	float half_w = streak_w * (1.0 - 0.6 * max(u, 0.0)) * (0.5 + streak_hash(vec2(row + 7.0, float(i) * 1.3)));
	float body = 1.0 - smoothstep(half_w * 0.5, half_w, abs(d.x + wob));
	float gap = smoothstep(0.3, 0.42, abs(fract(rowc) - 0.5));
	float brk = step(mix(0.1, 0.6, u), streak_hash(vec2(row * 1.7, float(i) * 3.3 + 0.5)));
	float fade = pow(1.0 - max(u, 0.0), 1.3) * smoothstep(-0.06, 0.02, u);
	return body * (1.0 - gap) * brk * fade * clamp(a.w * light_k * 2.0, 0.0, 1.0);
}

// the strongest streak at m
float streak_cover(vec2 m) {
	float s = 0.0;
	for (int i = 0; i < light_n; i++) {
		s = max(s, streak(i, m));
	}
	return s;
}

// the band-edge pen phase of fragment fw (FRAGCOORD + world_px): 45-degree strokes locked to the world
float light_hatch(vec2 fw) {
	return abs(fract((fw.x - fw.y) / light_hatch_px) - 0.5) * 2.0;
}

// light i's band count at world metres m: 0 outside it, up to its `bands` at the centre; each band edge is a
// hatched fringe (as light_ink.gdshader)
float light_band(int i, vec2 m, float hatch) {
	vec4 a = light_a[i];
	vec2 d = m - a.xy;
	float r2 = dot(d, d);
	if (r2 >= a.z * a.z) {
		return 0.0;
	}
	vec4 b = light_b[i];
	float v = 1.0 - sqrt(r2) / a.z;
	if (b.y > 0.0) {
		float cs = cos(b.x), sn = sin(b.x);
		float ang = abs(atan(d.y * cs - d.x * sn, d.x * cs + d.y * sn));
		v *= 1.0 - smoothstep(b.y * 0.8, b.y, ang);
	}
	float k = v * b.z;
	return floor(k) + step(hatch, smoothstep(0.6, 1.0, fract(k)));
}

// that band as the light's share of the pixel, 0..1
float light_share(int i, float band) {
	return clamp(band / light_b[i].z * light_a[i].w * light_k, 0.0, 1.0);
}

// the strongest light's share at m (the grade's relief)
float light_cover(vec2 m, float hatch) {
	float lit = 0.0;
	for (int i = 0; i < light_n; i++) {
		lit = max(lit, light_share(i, light_band(i, m, hatch)));
	}
	return lit;
}
