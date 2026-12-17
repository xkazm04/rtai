shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float run;
varying vec3 world_pos;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 p = (world_pos.xz - vec2(.021,1.)*run)*vec2(.45,.71);
	float n = noise(p*.22);
	float q = noise(p+.18*n);
	float l = noise(p*1.9+q*.5);
	float wave = mix(q, l, .32);
	float surf = smoothstep(.56,.84,n);
	float wake = 1.-smoothstep(.5,8.,abs(world_pos.x-38.));
	float shoal = smoothstep(48.,89.,world_pos.x+n*16.);
	vec3 deep = mix(vec3(.002,.047,.248), vec3(.006,.373,.956), n);
	vec3 color = deep + surf*vec3(.007,.242,.067) + .038*q;
	color += vec3(.013,.146,.071)*(wake+shoal);
	float crest = smoothstep(.773,.842,wave+surf*.151+wake*.229);
	float lace = 1.-smoothstep(.01,.057,abs(wave-.5));
	float foam = crest + lace*(surf + wake*.646 + shoal*.191);
	float gleam = smoothstep(.814,.842,l+q*.079)*smoothstep(.43,.64,n);
	color += vec3(.613,.779,.894)*(foam + gleam)*(1.-smoothstep(68.,124.,length(VERTEX)));
	ALBEDO = mix(color, vec3(.35,.566,.92),smoothstep(26.,224.,length(VERTEX)));
}
