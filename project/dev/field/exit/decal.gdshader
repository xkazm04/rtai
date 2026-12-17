shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform bool ink;
varying vec3 effect;
void vertex() {
	effect = INSTANCE_CUSTOM.xyz;
}
float spray(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p);
	float mask = 1.-smoothstep(.31,.96,r);
	vec3 tint = vec3(.005,.001,.009);
	if(effect.x > .5){
		float a = atan(p.y,p.x);
		float edge = .368 + .123*sin(a*8.) + .132*cos(a*5.) + .051*sin(a*27.);
		edge += .144 * smoothstep(.926,.995,sin(a*17.));
		p.x += .093 * sin(p.y*8.);
		r = length(p);
		float fleck = spray(floor(p*21.));
		float spray_radius = .374*step(.896,fleck);
		float drip = 1.-smoothstep(spray_radius,spray_radius+.03,length(fract(p*21.)-.5));
		mask = max(1.-smoothstep(edge-.025,edge+.028,r),drip*step(r,.812));
		tint = ink ? vec3(.04,.007,.08) : mix(vec3(.24,.001,.004),vec3(.813,.002,.023),clamp(.17+fleck*.28+.73*r,0.,1.));
	}
	ALBEDO = tint;
	ALPHA = mask * effect.y;
}
