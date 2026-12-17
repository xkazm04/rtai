shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
void fragment() {
	float peak = smoothstep(.72,.96,max(COLOR.r,COLOR.g));
	float halo = step(COLOR.a,.7) * (1. - smoothstep(.0,1.,abs(UV.x)));
	ALBEDO = COLOR.rgb * (1. + peak * 1.498 + halo*.813);
	ALPHA = COLOR.a * mix(1., halo, step(COLOR.a,.7));
}
