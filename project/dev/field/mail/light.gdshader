shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
void fragment() {
	float z = 1. - UV.x;
	float x = abs(UV.y - .5) * 2.;
	float w = .049 + .87 * z;
	float beam = (1. - smoothstep(.491, 1., x / w)) * exp(-z * 4.316);
	float halo = exp(-length(vec2(z * 3., x)) * 8.071);
	float focus = 1. - smoothstep(.0, .541, x / w);
	float v = length(VERTEX);
	float distance_fade = smoothstep(23., 66., v) * (1. - smoothstep(245., 462., v));
	ALBEDO = vec3(1.643, .642, .152);
	ALPHA = (beam * (.192 + .097 * focus) + halo * .713) * distance_fade;
}
