shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
// Each connected droplet carries one set of impact and launch parameters
// in the vertex paint. A churning sheet of smaller bubbles hides its feet.
uniform float beat;
varying float gleam;
varying float mass;
void vertex() {
	vec3 seed = COLOR.rgb;
	float drop = step(.404,seed.b);
	float cycle = 1.04 + seed.g * 1.017;
	float offset = .169 * MODEL_MATRIX[3].x + .319 * MODEL_MATRIX[3].z;
	float h = fract(beat * cycle + seed.b * 20.513 + offset);
	float crossflow = sin(59.3 * seed.g + seed.r * 23.047);
	float span = 2.757 * (seed.r - .5);
	float drift = (seed.g - .397) * .917;
	float arch = mix(.096 + .199 * seed.b, .184 + .679 * seed.g * seed.g, drop);
	VERTEX.y *= 1.093 + drop * .581 * abs(h-.5);
	VERTEX.x += span + drift * h + .054 * sin(beat * 4.12 + seed.g * 49.819);
	VERTEX.y += 4. * h * (1.-h) * arch - .054;
	VERTEX.z += .128 * crossflow + (.177 + seed.b * .945) * h;
	mass = smoothstep(.0,.137,h) * (1.-smoothstep(.628,1.,h));
	gleam = .41 + .473 * seed.g + .29 * drop;
}
void fragment() {
	float rim = .51 + .49 * max(0., dot(NORMAL,VIEW));
	ALBEDO = vec3(.471,1.56,1.419) * gleam * rim;
	ALPHA = .733 * mass;
}
