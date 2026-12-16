shader_type spatial;
render_mode unshaded, cull_front;
uniform float weight=.0023;
void vertex() {
	float size=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	VERTEX+=NORMAL*min(weight*size,.036);
}
void fragment() {
	ALBEDO=mix(vec3(.006,.009,.025),vec3(.151,.321,.645),smoothstep(30.,255.,length(VERTEX)));
}
