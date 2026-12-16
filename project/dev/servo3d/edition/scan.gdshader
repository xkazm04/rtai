shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float phase;
void fragment() {
	float u=UV.x/max(UV.y,.001);
	float line=sin(UV.y*122.+phase*2.7);
	float hatch=smoothstep(-.1,.2,line);
	float edge=smoothstep(.86,.95,abs(u));
	float reach=1.-smoothstep(.85,1.,UV.y);
	ALBEDO=vec3(1.,.121,.009);
	ALPHA=(.144+.24*hatch+.28*edge)*reach;
}
