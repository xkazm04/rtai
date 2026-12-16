shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float beat=0.;
varying vec2 world;

float hash(vec2 p) {
	vec3 q=fract(p.xyx*vec3(.104,.112,.117));
	q+=dot(q,q.yzx+24.14);
	return fract((q.x+q.y)*q.z);
}
void vertex(){
	world=VERTEX.xz;
}
void fragment(){
	vec2 p=world;
	vec2 scaled=p*vec2(.183,1.98)+vec2(beat*.27,sin(p.x*.54+beat*.31)*.39);
	float n=hash(floor(scaled));
	float swell=sin(p.x*.294+beat*.24)*cos(p.y*.29-beat*.43)*.5+.5;
	float foam=smoothstep(.925,.994,n)*(1.-smoothstep(.13,.5,abs(fract(scaled.x)-.5)));
	float wave=foam*(.55+.45*cos(n*21.+beat*1.83+p.y*.56));
	vec3 water=mix(vec3(.005,.176,.517),vec3(.007,.488,.796),.46*swell+.17*n);
	water+=wave*vec3(.74,1.14,1.27);
	ALBEDO=water;
}
