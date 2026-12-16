shader_type sky;
uniform sampler2D town : source_color, filter_linear, repeat_disable;


void sky() {
	float x = atan(EYEDIR.x,-EYEDIR.z)/TAU;
	float u = abs(fract(x*2.+.342)*2.-1.);
	float v = .596 - asin(clamp(EYEDIR.y,-1.,1.))*1.09;
	float upper = 1.-smoothstep(.2,.48,v);
	u += upper*.0025*sin(v*17.);
	vec3 line = texture(town,vec2(u,v)).rgb;
	float paper = dot(line,vec3(.46,.42,.12));
	float mist = smoothstep(.26,.64,v);
	float faint = mix(.048,.167,mist);
	COLOR = vec3(mix(faint,.9,paper));
}
