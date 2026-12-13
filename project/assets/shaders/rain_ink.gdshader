shader_type canvas_item;
// n39 gfx: rain as pen work (core/render/rain_layer.gd), a full-screen layer above the lights. Two families of short
// slanted strokes fall across the page: a paper family (it reads on the charcoal street) and an ink family (it
// reads on the pale pavement), each column with its own speed and phase, most of them empty, so the fight under it
// stays readable. Locked to the world (world_px), so walking does not drag the rain along.
// No screen read: the cost is two lattice fetches per family.

uniform sampler2D grime_tex : filter_nearest, repeat_enable; // GrimeLattice, read at texel centres (a hash)
uniform vec2 world_px = vec2(0.0);
uniform float amount = 1.0;
uniform float t = 0.0;            // seconds, from the sim tick (RainLayer)
uniform float col_px = 11.0;      // px between rain columns
uniform float len_px = 150.0;     // px between two drops of one column
uniform float dash = 0.22;        // the drop's length as a share of len_px
uniform float speed = 6.5;        // column lengths a second
uniform float density = 0.22;     // share of slots that carry a drop
uniform float paper_k = 0.5;
uniform float ink_k = 0.3;
uniform vec3 paper_tone = vec3(0.949, 0.910, 0.835);
uniform vec3 ink_tone = vec3(0.090, 0.075, 0.106);
const vec2 FALL = vec2(0.2425, 0.9701); // the fall direction (14 degrees off vertical)

float hash(vec2 cell) {
	return texture(grime_tex, (cell + 0.5) / 128.0).r;
}

// one family: x = the stroke's coverage. seed shifts the columns.
float family(vec2 p, float seed) {
	float across = (p.x * FALL.y - p.y * FALL.x) / col_px + seed * 37.0;
	float col = floor(across);
	float h = hash(vec2(col, seed * 11.0));
	float along = dot(p, FALL) / len_px - t * speed * (0.8 + 0.4 * h) + h * 17.0;
	float slot = floor(along);
	float live = step(1.0 - density, hash(vec2(col * 3.0 + seed, slot)));
	float f = fract(along);
	float body = smoothstep(1.0 - dash, 1.0 - dash * 0.4, f) * (1.0 - smoothstep(0.985, 1.0, f));
	float thin = 1.0 - smoothstep(0.06, 0.13, abs(fract(across) - 0.5));
	return live * body * thin;
}

void fragment() {
	vec2 p = FRAGCOORD.xy + world_px;
	float a = family(p, 1.0) * paper_k;
	float b = family(p + vec2(4.0, 60.0), 2.0) * ink_k;
	vec3 c = mix(ink_tone, paper_tone, step(b, a));
	COLOR = vec4(c, max(a, b) * amount);
}
