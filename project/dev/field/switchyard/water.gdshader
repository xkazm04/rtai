shader_type canvas_item;
render_mode unshaded;

// The molten waste channel runs below the rescue train. Advect sharp,
// broken slashes of ivory upward over a slower layer of cooling slag.
uniform float shift;
uniform float clock;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p) {
	vec2 i=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.0-2.0*u);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),
		mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
void fragment(){
	vec2 p = UV*vec2(1280.,228.) + vec2(shift,0.);
	p.x += p.y*.54;
	vec2 wind = p*vec2(.014,.0074) + vec2(-clock*.56,clock*1.41);
	float folds = noise(wind);
	float wisps = noise(wind*3.1 + folds*.97 + vec2(0.,clock*1.6));
	float fleck = noise(wind*8.17 + vec2(-clock,clock*4.1));
	float grain = hash(floor(p));
	float heat = .68*folds + .27*wisps + .13*fleck + UV.y*.93 + .133*grain;
	vec3 c = mix(vec3(.69,.024,.002),vec3(1.,.26,.012),smoothstep(.8,1.,heat));
	c = mix(c,vec3(1.,.67,.042),smoothstep(1.11,1.135,heat));
	c = mix(c,vec3(1.,.93,.64),smoothstep(1.25,1.3,heat));
	float a = smoothstep(.71,.81,heat)*smoothstep(.01,.42,UV.y);
	COLOR=vec4(c,a*.87);
}
