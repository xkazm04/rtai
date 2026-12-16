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
	float surf = smoothstep(.59,.87,n);
	vec3 color = mix(vec3(.002,.09,.43), vec3(.012,.361,.97),n);
	color += surf*vec3(.004,.344,.19)+.043*q;
	float foam = smoothstep(.815,.86,wave+surf*.117) + (1.-smoothstep(.01,.033,abs(wave-.5)))*surf;
	color += vec3(.584,.69,.79)*foam*(1.-smoothstep(68.,124.,length(VERTEX)));
	ALBEDO = mix(color, vec3(.35,.566,.92),smoothstep(26.,224.,length(VERTEX)));
}
