shader_type spatial;
render_mode unshaded, cull_front;
uniform float width=.00103;

void vertex() {
	float d=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	VERTEX+=NORMAL*clamp(d*width,.003,.022);
}
void fragment() {
	ALBEDO=vec3(.01,.011,.036);
}
