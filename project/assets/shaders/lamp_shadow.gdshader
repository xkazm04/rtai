shader_type canvas_item;
// n43 light: a body's shadow thrown by a lamp, as pen work (features/characters/lamp_shadows.gd). The quad carries
// the body's own drawing laid on the ground away from the light; its alpha is the silhouette. Inside it the ink is
// the family of every ground shadow in the game (contact_hatch, cast_shadow): world-locked 45-degree strokes over a
// light wash, heavy at the feet and thinning toward the head, where the light creeps round the body.
// COLOR.r = how far along the shadow (0 feet, 1 head), COLOR.a = the light's strength there.

uniform sampler2D grime_tex : filter_linear, repeat_enable; // GrimeLattice: the stroke wobble and gaps
uniform vec4 ink : source_color = vec4(0.090, 0.075, 0.106, 1.0);
uniform float period = 4.5;  // canvas px between strokes (32 px/m: 14 cm)
uniform float wash = 0.46;   // the ink kept between the strokes
uniform vec2 cov = vec2(0.74, 0.5); // stroke width as a share of the period, at the feet and at the head

varying vec2 w;
varying vec2 at; // (how far along, strength): fragment COLOR already holds the texture's own colour

float tnoise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	return texture(grime_tex, (i + f * f * (3.0 - 2.0 * f) + 0.5) / 128.0).r;
}

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	at = COLOR.ra;
}

void fragment() {
	float shape = smoothstep(0.35, 0.65, texture(TEXTURE, UV).a);
	float far = at.x;
	float along = (w.x - w.y) * 0.7071;
	float across = (w.x + w.y) * 0.7071 + (tnoise(vec2(along * 0.05, 1.7)) - 0.5) * 2.0;
	float gap = step(0.12, tnoise(vec2(along * 0.07, floor(across / period) * 4.3)));
	float f = abs(fract(across / period) - 0.5) * 2.0;
	float c = mix(cov.x, cov.y, far);
	float line = (1.0 - smoothstep(c - 0.2, c + 0.2, f)) * gap;
	COLOR = vec4(ink.rgb, shape * at.y * mix(wash * (1.0 - 0.5 * far), 1.0, line));
}
