shader_type canvas_item;
// n39 gfx "street wear": a print layer over the printed world frame, under the actors (core/render/street_wear.gd).
// The poster's asphalt is drawn (cracks, repair patches, tyre arcs, oil, puddles, grit); the game's road and arena
// floor were one flat charcoal field. This pass finds that field by tone (the charcoal density band, neutral chroma)
// plus a flatness test (four taps flat_m away must be charcoal too, so the wear stops short of every prop, wall,
// marking and drawn line) and prints the wear into it.
//  - anchored in world METRES (world_px locks the fragment, inv_x / inv_y turn it into world px), so nothing swims or rescales when the
//    camera moves, zooms or tilts; line widths are in screen px (px_per_m)
//  - ink and paper only: every term mixes toward ink_tone / paper_tone or multiplies by a neutral, so the colour law
//    (red = blood, teal = souls) cannot move
//  - wet (0..1): the share of the street under water (a rain look raises it; 0 = a few standing puddles)
//  - the pavement gets the poster's dirty joints in the same pass: a grey-brown wash along every ink line on the paper

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform sampler2D grime_tex : filter_linear, repeat_enable; // GrimeLattice, 128 x 128 value lattice
uniform vec2 inv_x = vec2(1.0, 0.0);
uniform vec2 inv_y = vec2(0.0, 1.0);
uniform vec2 world_px = vec2(0.0); // the lock: FRAGCOORD.xy + world_px is the world point in screen px (as every print shader)
uniform float px_per_m = 32.0;   // render px per world metre
uniform float amount = 1.0;
uniform float wet = 0.0;
uniform float rain = 0.0;        // 1 while it rains: drop rings on the street, more of them on standing water
uniform float band_lo = 0.52;    // the charcoal's print density band (dens(): street 0.71-0.86, arena floor 0.6-0.72)
uniform float band_hi = 0.93;
uniform float flat_m = 0.22;     // the flatness taps' reach in metres
// the road's own tint. Round 1 warmed it toward the poster's charcoal (82,75,67); measured under --n39=on that moved the
// ground INTO the fighters' hue (Rivet and the three new machines are orange-brown to olive: CIELAB distance to the
// road fell 8-17 %). A slightly cool charcoal is the complement of every warm body on it: +15-22 % against the base.
uniform vec3 road_tint = vec3(0.97, 1.0, 1.05);
uniform float crack_k = 0.72;
uniform float patch_k = 0.75;
uniform float tyre_k = 0.7;
uniform float oil_k = 0.6;
uniform float puddle_k = 0.7;
uniform float puddle_day = 0.0;  // the share of a puddle drawn under a dry sky (0 = none)
uniform float grit_k = 0.4;
uniform float grime_k = 0.85;      // dirt along the ink lines on the paper (0 = the clean pavement)
uniform float grime_amt = 1.0;     // its share at this zoom (StreetWear.grime_at: about 0.6 at 32 px/m, 1 from 44 px/m);
                                   // the eight taps a pixel are skipped at 0
uniform vec3 wet_paper = vec3(0.86, 0.87, 0.9); // wet paper's multiply at wet = 1
uniform float paper_hi = 0.2;      // print density below which a pixel is paper (the pavement reads 0.05-0.07)
uniform float grime_near_m = 0.06; // the near ring's reach in metres
uniform float grime_far = 3.4;     // the far ring's reach, x the near one (diagonal)
uniform float grime_cut = 0.46;    // the blotch lattice threshold: lower = more of each line is dirty
uniform vec3 grime_tone = vec3(0.77, 0.74, 0.7); // the dirt's multiply: a neutral grey-brown, never a red
uniform vec3 paper_tone = vec3(0.949, 0.910, 0.835);
uniform vec3 ink_tone = vec3(0.090, 0.075, 0.106);

// round 2: the light model's lights, printed into the ground under the actors (ground_light.gdshaderinc)
#include "res://assets/shaders/ground_light.gdshaderinc"

// rain: the wake of the car the player drives (features/city/view/car_wake.gd): its two rear tyres' recent track as
// points (x m, y m, fade 1..0, 0), newest last. The tyres push the water aside: two dry-brushed pale lines that fade.
uniform int wake_n = 0;
uniform vec4 wake_l[12];
uniform vec4 wake_r[12];
uniform float wake_w = 0.1;      // a track's half-width in metres
uniform float wake_k = 0.55;
uniform float glint_rows = 4.0;  // rows of light glints per metre on wet ground
uniform float glint_cut = 0.6;   // the lattice threshold: lower = more of each row is a dash
uniform float glint_k = 1.0;
// n40 gfx (--look-n40; n40 = 0 leaves the print exactly as n39 drew it): the wet street as reflections
uniform float n40 = 0.0;
uniform float pave_wet = 0.8;    // n40: a standing-water blotch on the soaked pavement prints at this
uniform float pave_m = 1.6;      // n40: how far from the road's charcoal the pavement still holds water (m)
uniform float rain_t = 0.0;      // the rain's clock in seconds from the sim tick (RainLayer): a replay rains the same
uniform float wet_road = 0.8;    // the soaked road's multiply at wet = 1 (water darkens asphalt; lights cut out of it)
uniform float sky_k = 0.1;       // a puddle mirrors the sky: its sheet lifts toward paper by this at wet = 1
uniform float pool_k = 0.6;      // a puddle inside a light catches it: the light's ink over the water
// n40: feet in the rain (features/city/view/foot_splash.gd): (x m, y m, age 0..1, 0) per splash
uniform int splash_n = 0;
uniform vec4 splash[16];
uniform float splash_k = 0.85;
uniform float ink_keep = 0.0;    // n43 light: 1 = a light lifts the ground's tone and leaves its drawn ink lines ink
uniform float streak_k = 1.0;    // every light lays a broken streak down the wet road (ground_light: streak())

float vnoise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	return texture(grime_tex, (i + f * f * (3.0 - 2.0 * f) + 0.5) / 128.0).r;
}

// one random value per cell and channel k (the lattice's own values, read at texel centres)
float cellv(vec2 cell, float k) {
	return texture(grime_tex, (cell + k * vec2(17.0, 59.0) + 0.5) / 128.0).r;
}

float dens(vec3 c) { return clamp((0.93 - dot(c, vec3(0.299, 0.587, 0.114))) * 1.2, 0.0, 1.0); }

// the density of NEUTRAL ink only: a blood pool, a vermilion cue, a teal soul or an amber crate is not a line that
// gathers dirt, so no grey wash ever sits against an accent's edge
float inkd(vec3 c) {
	float ch = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
	return dens(c) * (1.0 - smoothstep(0.26, 0.36, ch));
}

float band(vec3 c) {
	float d = dens(c);
	float ch = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
	return smoothstep(band_lo, band_lo + 0.05, d) * (1.0 - smoothstep(band_hi, band_hi + 0.04, d)) * (1.0 - smoothstep(0.09, 0.16, ch));
}

// one crack family: half-integer isolines of a warped coordinate across dir, each line broken into its own runs;
// the pen pressure (width) wanders along the line. px = metres per screen px.
float crack(vec2 m, vec2 dir, float seed, float px) {
	vec2 q = m * 0.15;
	float x = dot(q, dir) + 0.5 * vnoise(q * 0.7 + seed) + 0.07 * vnoise(q * 9.0 + seed * 1.7);
	float press = 0.9 + 1.8 * vnoise(q * 2.3 + seed * 5.0);
	float ln = 1.0 - smoothstep(0.5, 1.0, abs(fract(x) - 0.5) / (0.15 * px * press));
	return ln * smoothstep(0.56, 0.62, vnoise(q * 1.3 + seed * 3.1 + floor(x) * 7.3));
}

// a repair patch: 0 outside; x = fill, y = seam. One candidate per 8 m cell.
vec2 patch(vec2 m, float px) {
	vec2 cell = floor(m / 8.0);
	if (cellv(cell, 1.0) < 0.6) {
		return vec2(0.0);
	}
	vec2 f = m - cell * 8.0;
	vec2 ctr = vec2(2.5) + 3.0 * vec2(cellv(cell, 2.0), cellv(cell, 3.0));
	vec2 half = vec2(0.7 + 1.3 * cellv(cell, 4.0), 0.5 + 0.9 * cellv(cell, 5.0));
	vec2 dq = abs(f - ctr) - half;
	float sd = max(dq.x, dq.y) + 0.06 * (vnoise(m * 2.6 + cell) - 0.5);
	float fill = 1.0 - smoothstep(-px, px, sd);
	// the tar seam is inked on the two sides away from the light (right and bottom) with a wandering pressure: a slab
	// set into the road. A closed dashed rectangle read as a painted marking, or a zone on an arena floor.
	vec2 e = f - ctr;
	float shade = dq.x > dq.y ? step(0.0, e.x) : step(0.0, e.y);
	float line = (1.0 - smoothstep(1.2 * px, 2.4 * px, abs(sd))) * shade * (0.35 + 0.65 * smoothstep(0.2, 0.5, vnoise(m * 1.7 + cell * 3.0)));
	return vec2(fill, line);
}

// a pair of tyre arcs through a 16 m cell: dry-brush rubber, fading out toward the cell's rim
float tyre(vec2 m) {
	vec2 cell = floor(m / 16.0);
	if (cellv(cell, 6.0) < 0.45) {
		return 0.0;
	}
	vec2 g = m - cell * 16.0 - 8.0;
	float fade = 1.0 - smoothstep(4.5, 7.5, length(g));
	if (fade <= 0.0) {
		return 0.0;
	}
	float r = 6.0 + 12.0 * cellv(cell, 7.0);
	float a = 6.2832 * cellv(cell, 8.0);
	vec2 rel = g - r * vec2(cos(a), sin(a));
	float dist = length(rel) - r;
	float track = 1.0 - smoothstep(0.12, 0.2, min(abs(dist - 0.72), abs(dist + 0.72)));
	float along = atan(rel.y, rel.x) * r;
	float tread = 0.5 + 0.5 * smoothstep(0.35, 0.65, vnoise(vec2(dist * 22.0, along * 0.35) + cell * 5.0));
	float skip = smoothstep(0.3, 0.5, vnoise(vec2(along * 0.5, 3.7) + cell * 9.0));
	return track * tread * skip * fade;
}

// the faded distance mask of one tyre track (wake_l or wake_r is copied in by the caller's index) at m
float track_seg(vec2 m, vec4 a, vec4 b, float px) {
	vec2 ab = b.xy - a.xy;
	float t = clamp(dot(m - a.xy, ab) / max(dot(ab, ab), 1e-5), 0.0, 1.0);
	float sd = length(m - a.xy - ab * t);
	return (1.0 - smoothstep(wake_w, wake_w + 1.5 * px, sd)) * mix(a.z, b.z, t);
}

// n40: the splashes at m as (crown, wet spot): a bold paper ring widening from where the foot struck, with four
// drops thrown out of it early, and a dark wet spot inside that dries as it ages
vec2 splashes(vec2 m, float px) {
	vec2 o = vec2(0.0);
	for (int i = 0; i < splash_n; i++) {
		vec4 s = splash[i];
		vec2 d = m - s.xy;
		float r = length(d);
		if (r > 0.8) {
			continue;
		}
		float age = s.z;
		float fade = (1.0 - age) * (1.0 - age);
		float ring = 1.0 - smoothstep(0.045, 0.045 + 1.5 * px, abs(r - 0.12 - age * 0.5));
		float fan = abs(fract(atan(d.y, d.x) / 1.5708 + s.x * 3.1) - 0.5);
		float drop = (1.0 - smoothstep(0.04, 0.04 + 1.5 * px, length(vec2(r - 0.22 - age * 0.6, fan * r * 1.4))))
			* step(age, 0.5);
		float spot = 1.0 - smoothstep(0.1 + age * 0.4, 0.12 + age * 0.4 + 1.5 * px, r);
		o = max(o, vec2(max(ring, drop) * fade, spot * (1.0 - age)));
	}
	return o;
}

float wake(vec2 m, float px) {
	float w = 0.0;
	for (int i = 0; i + 1 < wake_n; i++) {
		w = max(w, max(track_seg(m, wake_l[i], wake_l[i + 1], px), track_seg(m, wake_r[i], wake_r[i + 1], px)));
	}
	return w;
}

// every live light's bands over ground colour o at fragment fw (FRAGCOORD + world_px). An accent on the ground
// (a blood pool, a vermilion cue, a teal soul) keeps its own ink: light never turns red into pink.
// On wet ground (sheen > 0: the rain's road, a puddle) the strongest light also breaks into short flat dashes of its
// own ink in world-anchored rows: the reflection as a printed shape, not a gloss.
vec3 lit(vec3 o, vec2 fw, float sheen, float pud) {
	float keep = 1.0 - smoothstep(0.26, 0.36, max(o.r, max(o.g, o.b)) - min(o.r, min(o.g, o.b)));
	keep *= 1.0 - ink_keep * (1.0 - smoothstep(0.12, 0.3, dot(o, vec3(0.299, 0.587, 0.114))));
	if (keep <= 0.0) {
		return o;
	}
	vec2 m = (inv_x * fw.x + inv_y * fw.y) / 32.0;
	float hatch = light_hatch(fw);
	float top = 0.0;
	vec3 top_ink = paper_tone;
	for (int i = 0; i < light_n; i++) {
		float band = light_band(i, m, hatch);
		if (band <= 0.0) {
			continue;
		}
		vec4 cc = light_c[i];
		vec3 alt = vec3(floor(cc.w / 65536.0), mod(floor(cc.w / 256.0), 256.0), mod(cc.w, 256.0)) / 255.0;
		vec3 ink = mix(cc.rgb, alt, light_b[i].w * step(band, 1.0));
		float share = light_share(i, band) * (1.0 - wet_pool * streak_on * step(1e-4, sheen) * (1.0 - pud));
		o = mix(o, ink, share * keep);
		if (share > top) {
			top = share;
			top_ink = ink;
		}
	}
	if (streak_on > 0.0 && sheen > 0.0) {
		// the puddle inside a light holds it; every light's streak lies on the wet road
		o = mix(o, top_ink, top * top * pud * pool_k * keep);
		float st = 0.0;
		vec3 st_ink = paper_tone;
		for (int i = 0; i < light_n; i++) {
			float v = streak(i, m);
			if (v > st) {
				st = v;
				vec4 cc = light_c[i];
				st_ink = cc.rgb;
			}
		}
		o = mix(o, st_ink, st * streak_k * streak_on * keep);
	}
	if (sheen > 0.0 && top > 0.0) {
		float row = floor(m.y * glint_rows);
		float dash = step(glint_cut, vnoise(vec2(m.x * 1.1 + row * 0.37, row * 5.7)))
			* (1.0 - smoothstep(0.1, 0.2, abs(fract(m.y * glint_rows) - 0.5)));
		o = mix(o, top_ink, dash * sqrt(top) * sheen * glint_k * keep);
	}
	return o;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 c = texture(screen_tex, uv).rgb;
	float b0 = band(c) * amount;
	float d0 = dens(c);
	vec3 o = c;
	float sheen = 0.0; // how wet this ground pixel is, 0..1: a light on it breaks into glints (lit())
	float pud = 0.0;   // n40: how much of this pixel is standing water (lit(): a puddle catches the light)
	if (d0 < paper_hi) {
		if (grime_k * grime_amt > 0.0) {
			// the pavement: dirt gathers along what is drawn on the paper (tile joints, cracks, the foot of a prop or a
			// wall). A ring of near taps and a ring of far taps ask "is ink within reach?"; where it is, a blotchy
			// world-anchored lattice lays a neutral grey-brown wash, heaviest right at the line.
			vec2 r = SCREEN_PIXEL_SIZE * grime_near_m * px_per_m;
			float near = max(max(inkd(texture(screen_tex, uv + vec2(r.x, 0.0)).rgb), inkd(texture(screen_tex, uv - vec2(r.x, 0.0)).rgb)),
				max(inkd(texture(screen_tex, uv + vec2(0.0, r.y)).rgb), inkd(texture(screen_tex, uv - vec2(0.0, r.y)).rgb)));
			vec2 q = r * grime_far;
			float far = max(max(inkd(texture(screen_tex, uv + q).rgb), inkd(texture(screen_tex, uv - q).rgb)),
				max(inkd(texture(screen_tex, uv + vec2(q.x, -q.y)).rgb), inkd(texture(screen_tex, uv + vec2(-q.x, q.y)).rgb)));
			float e_near = smoothstep(0.24, 0.5, near);
			float edge = max(e_near, smoothstep(0.24, 0.5, far));
			if (edge > 0.0) {
				vec2 fw = FRAGCOORD.xy + world_px;
				vec2 m = (inv_x * fw.x + inv_y * fw.y) / 32.0;
				float n = vnoise(m * 1.9 + 13.0) * 0.6 + vnoise(m * 6.5 + 4.0) * 0.4;
				// hard-edged blots: the lattice passes its threshold easily at the line, hardly a hand's width away
				float blot = smoothstep(grime_cut, grime_cut + 0.04, n - 0.2 * (1.0 - e_near));
				float dirt = edge * blot * (1.0 - smoothstep(paper_hi - 0.06, paper_hi, d0));
				o = mix(c, c * grime_tone, dirt * grime_k * grime_amt * amount);
			}
		}
		// rain: wet paper prints a shade darker and cooler (the pavement, the kerb, a roof), so the page reads soaked
		o *= mix(vec3(1.0), wet_paper, wet);
		if (n40 > 0.0 && wet > 0.0) {
			// n40: the soaked pavement darkens in blotches of standing water, only within reach of the road (four
			// taps pave_m away find the charcoal), so the roofs stay dry and the kerb side reads wet
			vec2 rq = SCREEN_PIXEL_SIZE * pave_m * px_per_m;
			float near_road = max(max(band(texture(screen_tex, uv + vec2(rq.x, 0.0)).rgb), band(texture(screen_tex, uv - vec2(rq.x, 0.0)).rgb)),
				max(band(texture(screen_tex, uv + vec2(0.0, rq.y)).rgb), band(texture(screen_tex, uv - vec2(0.0, rq.y)).rgb)));
			if (near_road > 0.0) {
				vec2 fwp = FRAGCOORD.xy + world_px;
				vec2 mp = (inv_x * fwp.x + inv_y * fwp.y) / 32.0;
				float wn = vnoise(mp * 0.8 + 77.0) * 0.6 + vnoise(mp * 2.6 + 5.0) * 0.4;
				float wpatch = smoothstep(0.52, 0.54, wn) * smoothstep(0.1, 0.45, wet) * near_road;
				o = mix(o, o * pave_wet, wpatch * (1.0 - smoothstep(paper_hi - 0.06, paper_hi, d0)));
			}
		}
		if (splash_n > 0 && wet > 0.0) {
			// n40: on the wet pavement a splash prints as a wet-dark ring
			vec2 fws = FRAGCOORD.xy + world_px;
			vec2 sp = splashes((inv_x * fws.x + inv_y * fws.y) / 32.0, 1.0 / px_per_m);
			o = mix(o, o * 0.62, max(sp.x, sp.y * 0.6) * splash_k);
		}
	} else if (b0 > 0.0) {
		// flatness: the four neighbours flat_m away are charcoal too (else this is a line, a prop or an edge)
		vec2 r = SCREEN_PIXEL_SIZE * flat_m * px_per_m;
		vec3 n1 = texture(screen_tex, uv + vec2(r.x, 0.0)).rgb;
		vec3 n2 = texture(screen_tex, uv - vec2(r.x, 0.0)).rgb;
		vec3 n3 = texture(screen_tex, uv + vec2(0.0, r.y)).rgb;
		vec3 n4 = texture(screen_tex, uv - vec2(0.0, r.y)).rgb;
		float flatness = (band(n1) + band(n2) + band(n3) + band(n4)) * 0.25;
		float k = b0 * smoothstep(0.7, 0.98, flatness);
		if (k > 0.0) {
			vec2 fw = FRAGCOORD.xy + world_px;
			vec2 m = (inv_x * fw.x + inv_y * fw.y) / 32.0;
			float px = 1.0 / px_per_m;
			o = mix(o, clamp(o * road_tint, 0.0, 1.0), k);
			o = mix(o, o * wet_road, wet * n40 * k); // n40: the soaked road
			// repair patches: a darker, cooler slab in a broken ink outline
			vec2 pt = patch(m, px);
			o = mix(o, o * 0.84, pt.x * patch_k * k);
			o = mix(o, ink_tone, pt.y * patch_k * k);
			// tyre arcs
			o = mix(o, ink_tone, tyre(m) * tyre_k * k);
			// cracks: two families, long and branching
			float cr = max(crack(m, vec2(0.8, 0.6), 1.3, px), crack(m, vec2(-0.5, 0.866), 7.9, px));
			o = mix(o, ink_tone, cr * crack_k * k);
			// oil blots with satellite drops
			float field = vnoise(m * 0.9 + 31.7) * (0.74 + 0.26 * vnoise(m * 3.9 + 3.3));
			float blot = smoothstep(0.86, 0.875, field);
			float near = smoothstep(0.74, 0.84, field);
			blot = max(blot, smoothstep(0.82, 0.85, vnoise(m * 6.3 + 17.1)) * near);
			o = mix(o, ink_tone, blot * oil_k * k);
			// puddles: a calm darker sheet, a paper rim on the lit (up-left) side, an ink rim opposite, short glints
			float cut = mix(0.8, 0.46, wet);
			float p = vnoise(m * 0.22 + 50.3) * 0.7 + vnoise(m * 0.6 + 9.1) * 0.3;
			float inside = 0.0;
			// by day (wet 0) there is no standing water at all: round 2 filmed the day puddle's pale rim as an unexplained
			// loop on the road under a fight (a zone, to a player). Water comes with the rain (puddle_day is the dial).
			float pk = puddle_k * mix(puddle_day, 1.0, smoothstep(0.0, 0.3, wet));
			if (pk > 0.0 && p > cut - 0.02) {
				inside = smoothstep(cut, cut + 0.006, p);
				float rim = inside * (1.0 - smoothstep(cut + 0.006, cut + 0.022, p));
				vec2 m2 = m + vec2(0.2, 0.2);
				float p2 = vnoise(m2 * 0.22 + 50.3) * 0.7 + vnoise(m2 * 0.6 + 9.1) * 0.3;
				float lit = step(p, p2);
				vec3 calm = (c + n1 + n2 + n3 + n4) * 0.2 * road_tint;
				// by day the sheet is hardly darker than the road (a body-sized dark blob under a fight hid the dark machines);
				// the wet street keeps its darker water
				vec3 sheet = calm * mix(0.93, 0.82, wet);
				sheet = mix(sheet, mix(calm * wet_road, paper_tone, sky_k * wet), n40); // n40: water mirrors the sky
				o = mix(o, sheet, inside * pk * k);
				// n40: the soaked street's water has a soft edge (a full rim on every puddle drew a contour map)
				o = mix(o, mix(ink_tone, paper_tone, lit), rim * mix(0.6, 0.3 + 0.2 * wet, lit) * pk * k * (1.0 - 0.45 * n40));
				float row = floor(m.y * 3.2);
				float glint = step(0.72, vnoise(vec2(m.x * 1.4, row * 5.7))) * (1.0 - smoothstep(0.0, 1.5 * px * 3.2, abs(fract(m.y * 3.2) - 0.5)));
				o = mix(o, paper_tone, glint * inside * (1.0 - rim) * 0.22 * pk * k);
			}
			sheen = k * max(wet * 0.6, inside * (0.4 + 0.6 * wet));
			pud = inside * pk * k;
			// rain: one drop ring per 0.9 m cell, born on its own phase, widening and fading; bolder on water
			if (rain > 0.0) {
				vec2 rc = floor(m / 0.9);
				vec2 ctr = 0.25 + 0.5 * vec2(cellv(rc, 13.0), cellv(rc, 14.0));
				float beat = mix(TIME, rain_t, n40) * 1.1 + cellv(rc, 12.0) * 7.0; // n40: on the sim clock
				float age = fract(beat);
				// a cell is struck on one beat in three (on water: two in three), never all cells at once
				float struck = step(mix(0.68, 0.36, inside), cellv(rc + floor(beat) * vec2(5.0, 9.0), 15.0));
				float dist = length(m / 0.9 - rc - ctr) * 0.9;
				float ring = 1.0 - smoothstep(0.004, 0.004 + 1.5 * px, abs(dist - 0.03 - age * 0.27));
				o = mix(o, paper_tone, ring * struck * (1.0 - age) * (1.0 - age) * (0.3 + 0.45 * inside) * rain * k);
			}
			if (splash_n > 0 && wet > 0.0) {
				vec2 sp = splashes(m, px);
				o = mix(o, o * 0.55, sp.y * splash_k * k);
				o = mix(o, paper_tone, sp.x * splash_k * k);
			}
			if (wake_n > 1) {
				// dry-brushed: the line breaks where the lattice says the tyre skipped
				float brush = 0.55 + 0.45 * step(0.3, vnoise(m * 9.0 + 2.0));
				o = mix(o, paper_tone, wake(m, px) * brush * wake_k * k);
			}
			// grit: sparse light and dark specks, one per 6 cm cell
			float hv = cellv(floor(m * 16.0), 11.0);
			o = mix(o, paper_tone, step(0.988, hv) * 0.3 * grit_k * k);
			o = mix(o, ink_tone, step(hv, 0.01) * 0.6 * grit_k * k);
		}
	}
	if (light_n > 0) {
		o = lit(o, FRAGCOORD.xy + world_px, sheen, pud);
	}
	COLOR = vec4(o, 1.0);
}
