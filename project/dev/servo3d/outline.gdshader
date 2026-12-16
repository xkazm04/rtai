shader_type spatial;
render_mode unshaded, cull_front;
void vertex() {
	VERTEX += NORMAL * clamp(length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz)*.00115,.004,.026);
}
void fragment() {
	ALBEDO = vec3(.012,.008,.021);
}
