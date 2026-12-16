shader_type sky;
uniform sampler2D sunset : source_color, filter_linear, repeat_disable;

void sky() {
	float a = atan(EYEDIR.x, -EYEDIR.z) / TAU;
	float u = abs(fract(a * 1.59 + .388) * 2. - 1.);
	float v = .756 - asin(clamp(EYEDIR.y,-1.,1.)) * 1.8;
	vec3 c = texture(sunset,vec2(u,v)).rgb;
	c *= vec3(1.05,.963,.955);
	c += vec3(.089,.035,.02)*smoothstep(.53,.89,v);
	COLOR = mix(c,vec3(.19,.084,.162),smoothstep(.85,1.03,v));
}
