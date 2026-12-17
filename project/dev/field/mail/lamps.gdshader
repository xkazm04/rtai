shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
varying vec3 pos;
varying vec3 world;
varying float ground;
void vertex() {
	pos = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	ground = 1. - step(.01, abs(VERTEX.y - .049));
}
void fragment() {
	float dist = length(VERTEX);
	float forward = step(pos.z, 0.);
	float x = abs(pos.x) - .694;
	vec3 tint = mix(vec3(1.464,.018,.01),vec3(.709,.817,1.073),forward);
	float falloff;
	if (ground > .5) {
		float rain = texture(grain, world.xz * vec2(.462,.163)).r;
		float width = max(.016, 1. - (abs(pos.z) - 2.38) * .139);
		float edge = 1. - smoothstep(.0,.806,abs(x) + (.474 - rain) * .367);
		falloff = (.628 + .078 * forward) * width * sqrt(width) * edge * (.124 + rain * 2.163);
	} else {
		float d = length(vec2(x, pos.y - .63));
		falloff = exp(-d * d * 4.21) * .417 + exp(-d * d * 18.) * 1.577;
	}
	ALBEDO = tint;
	ALPHA = falloff * (1. - smoothstep(108., 379., dist));
}
