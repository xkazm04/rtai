shader_type sky;
uniform sampler2D clouds : source_color, filter_linear, repeat_disable;

void sky() {
	float theta = atan(EYEDIR.x, -EYEDIR.z) / TAU;
	float u = abs(fract(theta + .081*sin(TAU*theta) + .845) * 2. - 1.);
	float v = .803 - asin(clamp(EYEDIR.y,-1.,1.)) * 1.11;
	vec3 c = texture(clouds,vec2(u,v)).rgb;
	COLOR = mix(c*.76,vec3(.012,.024,.044),smoothstep(.85,1.03,v));
}
