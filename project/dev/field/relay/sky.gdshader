shader_type sky;
uniform sampler2D skyline : source_color, filter_linear, repeat_disable;

void sky() {
	float u = fract(atan(EYEDIR.x, -EYEDIR.z) * 4. / TAU + .093);
	float v = .881 - asin(clamp(EYEDIR.y,-1.,1.)) * 1.64;
	float h = v + .048 * sin(u * TAU) * (1.-v);
	vec3 day = texture(skyline,vec2(.12 + u * .88, h)).rgb;
	if (u > .864) {
		vec3 next = texture(skyline,vec2((u-.864)*.88, h)).rgb;
		day = mix(day, next, smoothstep(.864,1.,u));
	}
	day = mix(vec3(.008,.04,.5),day,smoothstep(0.,.04,h));
	COLOR = mix(day*vec3(1.02,.96,1.08) + vec3(.005,.007,.032),vec3(.29,.50,.92),smoothstep(.97,1.08,v));
}
