// n12 C1: the struck figure's ink line, pressed on the contact tick (InkHit). Draws its texture as it
// is (the card's own art) and inks every pixel whose ring at radius w crosses the alpha edge, on both sides,
// so the outline thickens by about 2 w. w = hit_edge screen px, wobbling on a 3-texel lattice of the
// figure itself (a pen line drawn on it, it moves with it). Only a struck card carries this material.
// n33 03i: `flash` is the hit flash over the card's REAL drawing (a raw colour card must never go through the
// parts' print pass, which posterises it to ink + cream): every pixel lifts toward cream by `flash`, its own
// dark outline (luma under ~0.3) less, so the figure keeps its colours, stripes and line and reads lit.
shader_type canvas_item;

uniform float hit_edge = 0.0;
uniform float alpha_cut = 0.45;
uniform float flash = 0.0;
uniform vec2 cells = vec2(1.0);  // the card's frame grid (hframes, vframes): the ring never reads a neighbour frame

const vec3 INK = vec3(0.106, 0.082, 0.090);
const vec3 CREAM = vec3(0.949, 0.910, 0.835);

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec4 c = COLOR;
	float luma = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(c.rgb, CREAM, flash * smoothstep(0.08, 0.32, luma));
	// Map a screen-space tap into atlas UV, preserving both axes under scaling, rotation and flip.
	mat2 uv_per_px = mat2(dFdx(UV), dFdy(UV));
	vec2 texel = floor(UV / TEXTURE_PIXEL_SIZE / 3.0);
	float w = hit_edge * (0.7 + 0.6 * hash(texel));
	float in_k = 0.0;
	float out_k = 0.0;
	vec2 cell = 1.0 / cells;
	vec2 lo = floor(UV * cells) * cell + TEXTURE_PIXEL_SIZE * 0.5;
	vec2 hi = lo + cell - TEXTURE_PIXEL_SIZE;
	for (int k = 0; k < 8; k++) {
		float an = float(k) * 0.785398;
		vec2 at = clamp(UV + uv_per_px * vec2(cos(an), sin(an)) * w, lo, hi);
		float a = texture(TEXTURE, at).a;
		in_k = max(in_k, step(alpha_cut, a));
		out_k = max(out_k, step(a, alpha_cut));
	}
	bool me = c.a >= alpha_cut;
	if (hit_edge > 0.0 && ((!me && in_k > 0.5) || (me && out_k > 0.5))) {
		COLOR = vec4(INK, 1.0);
	} else {
		COLOR = c;
	}
}
