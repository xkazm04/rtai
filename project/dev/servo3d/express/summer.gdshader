shader_type sky;
uniform sampler2D skyline : source_color, filter_linear, repeat_disable;


void sky() {
	float u = abs(fract(atan(EYEDIR.x, -EYEDIR.z) / TAU + .782) * 2. - 1.);
	float v = .981 - asin(clamp(EYEDIR.y,-1.,1.)) * 1.62;
	float offset = .07 * sin(u * TAU);
	vec3 day = texture(skyline,vec2(u, v + offset * (1.-v))).rgb;
	day = mix(vec3(.006,.039,.49),day,smoothstep(-.22,.01,v));
	COLOR = mix(day, vec3(.38,.62,.94),smoothstep(.97,1.04,v));
}
