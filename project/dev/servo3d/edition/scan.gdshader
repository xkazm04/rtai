shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float phase;
void fragment() {
	float u=UV.x/max(UV.y,.001);
	float line=sin(UV.y*161.+phase*3.1);
	float hatch=smoothstep(-.1,.2,line);
	float edge=smoothstep(.86,.95,abs(u));
	float reach=1.-smoothstep(.85,1.,UV.y);
	ALBEDO=vec3(1.,.165,.007);
	ALPHA=(.124+.174*hatch+.122*edge)*reach;
}
