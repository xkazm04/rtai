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
