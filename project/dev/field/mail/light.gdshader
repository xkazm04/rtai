shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
uniform float clock=0.;
uniform float travel=0.;
void fragment() {
	float depth=UV.y-travel;
	float fade=smoothstep(29.,83.,depth)*(1.-smoothstep(215.,445.,depth));
	float t=fract(UV.y*.029-clock*1.41);
	float taper=smoothstep(.22,.96,t)*(1.-smoothstep(.88,.995,t));
	float x=abs(UV.x*2.-1.);
	float gust=(1.-smoothstep(.027,.197,x))*(.44+2.93*taper);
	float vapour=(1.-smoothstep(.05,.97,x))*(.35+.37*taper);
	ALBEDO=COLOR.rgb;
	ALPHA=(gust+vapour)*COLOR.a*fade;
}
