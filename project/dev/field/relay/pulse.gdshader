shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
void fragment() {
	float peak=smoothstep(.72,.96,max(COLOR.r,COLOR.g));
	ALBEDO=COLOR.rgb*(1.+peak*.89);
	ALPHA=COLOR.a;
}
