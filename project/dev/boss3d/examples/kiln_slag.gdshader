shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform vec3 front;
varying float curl;
varying vec2 drift;

void vertex() {
	float theta = TAU * UV.x;
	float radius = front.x;
	float distance_out = max(0., radius + front.y * (UV.y * 2. - 1.));
	vec2 ray = vec2(cos(theta), sin(theta));
	float peak = .84 + .08 * cos(13.*theta - 3.1*radius) + .08 * sin(41.*theta + 6.4*radius);
	curl = smoothstep(.0,.63,UV.y) * (1.-smoothstep(.64,1.,UV.y)) * peak;
	VERTEX = vec3(ray.x * distance_out, .038 + front.z * .91 * curl, ray.y * distance_out);
	drift = vec2(theta, radius);
}

void fragment() {
	float x = UV.y;
	float a = drift.x;
	float t = drift.y;
	float ripple = sin(27.*a - 3.9*t + 8.7*x) * cos(53.*a + 9.1*x + 5.1*t);
	float flake = sin(95.*a + ripple * 2. + x * 40. - t * 5.4) * cos(71.*a - 16.*x + t*5.);
	float core = smoothstep(.56,.92,curl + .15*ripple + .12*flake);
	float streak = smoothstep(.72,.93,flake) * smoothstep(.2,.8,curl);
	float edge = smoothstep(.70,1.,x + .08*ripple);
	vec3 rust = mix(vec3(.24,.018,.02),vec3(2.06,.22,.006),smoothstep(.12,.46,x + .09*ripple));
	vec3 hot = mix(rust, vec3(3.21,1.87,.56),core);
	vec3 lead = mix(vec3(.88,.057,.006),vec3(2.1,.42,.013),.5 + .5 * ripple);
	float foam = smoothstep(.9,.985,x + .045*flake);
	float alpha = smoothstep(.0,.32,x + ripple * .14) * (1.-.54 * edge);
	ALBEDO = mix(hot, lead, edge) + vec3(1.,.88,.27) * (foam * 1.48 + streak);
	ALPHA = alpha * .97;
}
