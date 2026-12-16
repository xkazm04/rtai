shader_type sky;
uniform sampler2D clouds : source_color, filter_linear, repeat_disable;

void sky() {
	float theta = atan(EYEDIR.x, -EYEDIR.z) / TAU;
	float u = abs(fract(theta + .081*sin(TAU*theta) + .845) * 2. - 1.);
	float v = .78 - asin(clamp(EYEDIR.y,-1.,1.)) * 1.11;
	vec3 c = texture(clouds,vec2(u,v)).rgb;
	// A rain veil separates the distant ships from the viaduct silhouette.
	c = mix(c*.69, vec3(.067,.126,.211), .19*smoothstep(.42,.82,v));
	COLOR = mix(c,vec3(.012,.024,.044),smoothstep(.82,1.,v));
}
