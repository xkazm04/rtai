shader_type spatial;
render_mode unshaded, cull_front;
void vertex() {
	float range_z = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.)).z;
	VERTEX += NORMAL * clamp(range_z * .0109,.00016,.00062);
}
void fragment() {
	ALBEDO = vec3(.008,.009,.021);
}
