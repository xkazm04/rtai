shader_type sky;
uniform sampler2D skyline : source_color, filter_linear, repeat_disable;

void sky() {
	float u = fract(atan(EYEDIR.x, -EYEDIR.z) * 6. / TAU + .581);
	float v = .978 - asin(clamp(EYEDIR.y,-1.,1.)) * 2.92;
	float height = v + .046 * sin(u * TAU) * (1.-v);
	// Crossfade the two ends of the painted strip across the clear patch of sky.
	vec3 day = texture(skyline,vec2(.12 + u * .88, height)).rgb;
	if (u > .864) {
		vec3 next = texture(skyline,vec2((u-.864)*.88, height)).rgb;
		day = mix(day, next, smoothstep(.864,1.,u));
	}
	day = mix(vec3(.008,.04,.5),day,smoothstep(0.,.059,height));
	COLOR = mix(day*vec3(1.02,.94,1.05) + vec3(.005,.007,.032), vec3(.38,.62,.94),smoothstep(.97,1.04,v));
}
