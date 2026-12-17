shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float time;

float hash(vec2 p) {
	vec3 v=fract(vec3(p.xyx)*.1031);
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p) {
	vec2 i=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
void fragment() {
	vec2 p=(UV-.5)*2.;
	p.y=-p.y;
	vec2 q=vec2(1.,1.23)*p;
	float t=time;
	vec2 phase=p*4.43+vec2(t*.591,-t*1.72);
	float rough=noise(phase)+.41*noise(phase*2.761)+.16*noise(phase*6.073);
	float r=length(q)+.279*(rough-.724);
	float radius=.178+1.016*(1.-exp(-4.881*t));
	float blast=(1.-smoothstep(.059,.406,t))*(1.-smoothstep(radius-.27,radius,r));
	float air=1.-smoothstep(.017,.095,abs(r-radius));
	float heat=exp(-r*r*5.55)*(1.-smoothstep(.0,.214,t));
	float rim=1.-smoothstep(.0,.071,abs(r-radius+.153));
	vec3 charcoal=mix(vec3(.016,.006,.014),vec3(.183,.066,.136),smoothstep(.273,1.311,rough));
	vec3 fire=mix(vec3(1.946,.219,.026),vec3(3.964,1.261,.22),smoothstep(.19,1.26,rough));
	vec3 flare=vec3(4.427,2.426,.682);
	float soot=(1.-smoothstep(.076,.847,r))*smoothstep(.252,1.051,rough)*smoothstep(.04,.319,t);
	float fade=1.-smoothstep(.448,1.427,t);
	float haze=1.-smoothstep(.773,.995,length(p));
	ALBEDO=mix(charcoal,fire,blast);
	ALBEDO+=flare*(heat+.209*rim*blast);
	ALPHA=clamp(.541*soot*fade+.812*blast+.449*air*(1.-smoothstep(.092,.216,t)),0.,1.)*haze;
}
