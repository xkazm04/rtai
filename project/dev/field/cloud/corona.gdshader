shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

void fragment(){
	vec2 p = UV * 2. - 1.;
	float soft = 1. - smoothstep(.44,1.,abs(p.x));
	float hot = 1. - smoothstep(.06,.68,abs(p.x));
	vec3 hue = COLOR.rgb * COLOR.rgb;
	ALBEDO = hue * (1.3 + .97 * hot) + vec3(.34 * hot);
	ALPHA = COLOR.a * soft;
}
