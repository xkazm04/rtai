shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec2 worker;
uniform float lift;
uniform vec2 rear;
uniform vec2 front;
varying vec2 world;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float grain(vec2 p) {
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	vec2 i=floor(p);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float strike(float d,float w) {
	float dw=max(.001,fwidth(d));
	return (1.-smoothstep(w-.48*dw,w+.48*dw,abs(d)))*min(1.,2.*w/dw);
}
float contact(vec2 p,vec2 origin,float r) {
	vec2 offset=(p-origin)/r;
	return 1.-smoothstep(.31,1.21,dot(offset,offset));
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

void fragment() {
	vec2 p = world;
	float radial = length(p);
	float angle = atan(p.y,p.x);
	// The planks carry tool marks in their own direction, fading at grazing angles.
	vec2 cell = vec2(1.05,3.8);
	vec2 slot = p / cell;
	slot.y += floor(slot.x)*.381;
	vec2 edge = abs(fract(slot)-.5)*cell;
	float plate = hash(floor(slot));
	float scratch = grain(p*vec2(38.,2.8));
	float wear = grain(p*vec2(14.,6.9));
	float shallow = smoothstep(.008,.061,fwidth(p.x));
	float trough = mix(.113,.78,scratch);
	float cuts = mix(trough,.46,shallow)+.13*(plate-.51)+.21*(wear-.5);
	float seam = max(strike(.525-edge.x,.009),strike(1.9-edge.y,.011));
	float stud = strike(length(edge-vec2(.445,1.803))-.027,.013);
	float run = max(strike(radial-11.68,.084),strike(radial-11.23,.019));
	float band = strike(radial-11.91,.121)*step(.15,fract(angle*42./PI));
	float track = max(strike(radial-5.06,.027),strike(radial-5.16,.024));
	float metal = max(max(run,band),max(seam,stud));
	metal=max(metal,track*.85);
	float contact_shade = max(contact(p,worker,.52+lift*.11)/(1.+lift*2.7),max(contact(p,rear,.67),contact(p,front,.67)));
	float shade = 1.-max(.989*contact_shade,.972*metal);
	ALBEDO = vec3(cuts*shade);
	EMISSION = vec3(.068*cuts*shade);
}
void light() {
	DIFFUSE_LIGHT += vec3(.83*ATTENUATION);
}
