shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float strength=.82;

void fragment(){
	vec2 p=(UV-.5)*2.;
	float q=dot(p,p);
	float contact=(1.-smoothstep(.032,.692,q))*.38;
	float cast=(1.-smoothstep(.0,.992,q))*.268;
	float soft=exp(-q*6.)*.352;
	ALBEDO=vec3(.0026,.0015,.0086);
	ALPHA=strength*(contact+cast+soft);
}
