shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform vec3 tint=vec3(.105,1.,.759);
uniform float clock=0.;
uniform float near_gate=1.;
uniform float heading=0.;
uniform float clearing=0.;
uniform float final_gate=0.;
void fragment() {
	vec2 p=(UV-.5)*vec2(34.,-34.);
	float r=length(p);
	float halo=exp(-abs(r-10.95)*.682)*.32;
	float trace=smoothstep(.71,.95,sin(atan(p.y,p.x)*8.+clock*3.))*exp(-abs(r-10.4)*.36);
	vec2 d=vec2(cos(heading),sin(heading));
	vec2 local=vec2(dot(p,d),dot(p,vec2(-d.y,d.x)));
	float arrow=abs(abs(local.x+.83*abs(local.y)-.9)-1.22);
	float blur=max(.05,length(fwidth(local))*.487);
	float ink=(1.-smoothstep(.336,.39+blur,arrow))*(1.-smoothstep(1.37,1.44+blur,abs(local.y)));
	float ring=1.-smoothstep(.12,.22+blur,abs(r-1.42));
	ink=mix(ink,ring,final_gate)+.095*exp(-r*r*.059);
	float focus=1.-smoothstep(10.,17.,length(VERTEX));
	float pop=pow(max(0.,1.-abs(r-10.)*.21),1.71)*clearing;
	ALBEDO=tint;
	ALPHA=(halo+trace*.13+pop)*(.61+near_gate*.38)+ink*(1.68+near_gate*.71)*(1.-focus);
}
