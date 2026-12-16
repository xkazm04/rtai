shader_type sky;
uniform sampler2D sunset : source_color, filter_linear, repeat_disable;

void sky() {
	float a = atan(EYEDIR.x, -EYEDIR.z) / TAU;
	float u = abs(fract(a * 1.41 + .375) * 2. - 1.);
	float v = .771 - asin(clamp(EYEDIR.y,-1.,1.)) * 1.63;
	vec3 c = texture(sunset,vec2(u,v)).rgb;
	COLOR = mix(c,vec3(.19,.084,.162),smoothstep(.85,1.03,v));
}
