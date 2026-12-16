shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
void fragment() {
	float edge=abs(UV.x*2.-1.);
	ALBEDO=COLOR.rgb*1.61;
	ALPHA=COLOR.a*(1.-smoothstep(.16,1.,edge));
}
