shader_type canvas_item;
// n39 gfx: an actor's contact shadow as pen work (core/render/contact_hatch.gd). The n31 contact ink is eight nested
// soft ellipses; the poster's figures stand on short hatched ink. This material keeps the same rings (the same
// place, size and lift answer) and turns their soft alpha into pressure: world-locked 45-degree strokes, the same
// family as the prop and car cast shadows (cast_shadow.gdshader), heavy in the core and thinning out at the rim,
// over a light wash between them. Ink only: the vertex colour's rgb passes through.

uniform sampler2D grime_tex : filter_linear, repeat_enable;  // GrimeLattice: the stroke wobble and gaps
uniform float period = 4.5;   // canvas px between strokes (32 px/m: 14 cm)
uniform float gap_k = 0.45;   // share of a ring's alpha kept between the strokes
uniform float stroke_k = 2.3; // gain of a ring's alpha on a stroke
uniform float cov = 0.5;      // stroke width as a share of the period

varying vec2 w;

float tnoise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	return texture(grime_tex, (i + f * f * (3.0 - 2.0 * f) + 0.5) / 128.0).r;
}

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float along = (w.x - w.y) * 0.7071;
	float across = (w.x + w.y) * 0.7071 + (tnoise(vec2(along * 0.05, 1.7)) - 0.5) * 2.0;
	float row = floor(across / period);
	float gap = step(0.14, tnoise(vec2(along * 0.07, row * 4.3)));
	float f = abs(fract(across / period) - 0.5) * 2.0;
	float line = (1.0 - smoothstep(cov - 0.2, cov + 0.2, f)) * gap;
	COLOR = vec4(COLOR.rgb, clamp(COLOR.a * mix(gap_k, stroke_k, line), 0.0, 1.0));
}
