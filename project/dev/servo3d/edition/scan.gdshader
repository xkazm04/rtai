shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float phase;
uniform float alpha = 1.;
void fragment() {
	float u=UV.x/max(UV.y,.001);
	float line=sin(UV.y*301.+phase*2.7);
	float hatch=smoothstep(-.1,.2,line);
	float edge=smoothstep(.86,.95,abs(u));
	float reach=1.-smoothstep(.85,1.,UV.y);
	ALBEDO=vec3(1.,.181,.009);
	ALPHA=(.122+.37*hatch+.52*edge)*reach*alpha;
}
