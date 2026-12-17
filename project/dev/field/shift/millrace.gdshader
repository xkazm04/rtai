shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled;
uniform float beat;
varying float phase;
varying vec3 world_p;

float hash(vec2 p) {
	vec3 q=fract(vec3(p.xyx)*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p) {
	vec2 id=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(id),hash(id+vec2(1.,0.)),u.x),mix(hash(id+vec2(0.,1.)),hash(id+1.),u.x),u.y);
}
void vertex() {
	phase=MODEL_MATRIX[3].x*1.18;
	float h=UV.y;
	float t=beat+phase;
	VERTEX.z+=.08*sin(UV.x*64.+h*4.+t*4.)+.096*sin(h*5.-t*3.);
	VERTEX.z+=.974*sqrt(h);
	VERTEX.x*=1.+.017*h*sin(h*11.-t);
	VERTEX.y+=.248*sin(h*3.141593);
	world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	float t=beat+phase;
	float x=UV.x+.021*UV.y*sin(t*4.29+UV.x*39.-UV.y*6.);
	vec2 p=vec2(17.*x,1.89*UV.y-3.59*t);
	float f=noise(p)+.53*noise(p*2.6)+.143*noise(p*5.7);
	float fall=clamp(.17+f*.42,.16,.93);
	float stream=noise(vec2(31.*x,t*.76));
	float face=smoothstep(.35,1.06,stream+.46*f);
	float mist=smoothstep(.76,1.,UV.y+.096*(f-.76));
	float fringe=1.-smoothstep(.793,1.,abs(2.*x-1.));
	vec3 hue=mix(vec3(.006,.045,.053),vec3(.038,.471,.417),face);
	vec3 foam=vec3(.316,.814,.71)*pow(fall,2.8);
	ALBEDO=hue+foam+vec3(.155,.84,.783)*(mist*.938+smoothstep(.88,1.36,f)*.491);
	ALPHA=clamp(fringe*(.471+.337*face+.22*mist),0.,1.);
}
