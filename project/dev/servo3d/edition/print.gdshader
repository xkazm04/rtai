shader_type spatial;
render_mode unshaded, cull_front;

// Inverted hull. Offset in view space, so stretched hydraulic links retain a fine keyline.
void vertex() {
	vec3 v = (MODELVIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	vec3 normal = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	float nib = 2.84 - normal.y * .64 + normal.x * .21;
	float width = clamp(-v.z * nib / (410. * abs(PROJECTION_MATRIX[1][1])), .002, .11);
	vec3 center = MODELVIEW_MATRIX[3].xyz;
	vec3 outward = normalize(v-center);
	v += (normal * .68 + outward * .71) * width;
	v.z -= width * .32;
	POSITION = PROJECTION_MATRIX * vec4(v, 1.);
}

void fragment() {
	ALBEDO = vec3(.00518, .00518, .0185);
}
