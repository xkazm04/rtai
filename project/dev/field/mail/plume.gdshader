shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float clock=0.;

float hash(vec2 p) {
	vec3 z=fract(p.xyx*vec3(.1031,.11369,.13787));
	z+=dot(z,z.yzx+19.19);
	return fract((z.x+z.y)*z.z);
}
float noise(vec2 p) {
	vec2 cell=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(cell),hash(cell+vec2(1.,0.)),f.x),
	           mix(hash(cell+vec2(0.,1.)),hash(cell+1.),f.x),f.y);
}
void fragment() {
	vec2 p=UV*2.-1.;
	float d=length(p);
	vec2 drift=vec2(COLOR.g*9.18-clock*.925,clock*2.48);
	float wind=noise(p*2.9+drift)*.517+noise(p*6.37-drift)*.308+noise(p*17.9)*.175;
	float fuel=(.73+.83*wind)*COLOR.r*(1.-d*.483);
	float hot=smoothstep(.81,1.17,fuel);
	float edge=smoothstep(.47,.95,d+.639*(wind-.393));
	vec3 soot=mix(vec3(.006,.009,.021),vec3(.116,.096,.127),wind);
	vec3 flame=mix(vec3(1.873,.164,.012),vec3(3.2,1.529,.176),hot);
	ALBEDO=mix(soot,flame,smoothstep(.748,1.177,fuel));
	ALPHA=(1.-edge)*COLOR.a;
}
