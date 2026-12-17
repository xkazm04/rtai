shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
void fragment() {
	vec2 uv=UV*2.-vec2(1.,3.);
	float edge=abs(uv.x);
	float core=1.-smoothstep(.082,1.,edge);
	if(UV.y>.5){
		float d=length(uv);
		core=exp(-d*d*7.61)*.843 + exp(-d*12.01)*.751;
	}
	ALBEDO=COLOR.rgb*1.363;
	// Late wreckage can pass through the chase camera. Dissolve there,
	// leaving the nearer turbine cores intact.
	ALPHA = COLOR.a * core * smoothstep(3.1, 6.43, -VERTEX.z);
}
