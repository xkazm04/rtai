// Along-track haze measured in metres. The forward edge of each district
// changes colour first, so that the next bank of weather is visible on approach.
float district(float m, float start, float end) {
	return smoothstep(start - 207.0, start + 142.0, m) *
		(1.0 - smoothstep(end - 207.0, end + 142.0, m));
}

vec3 air(float m) {
	vec3 tint = vec3(.032, .058, .139);
	tint = mix(tint, vec3(.029, .104, .168), district(m, 672., 1600.));
	tint = mix(tint, vec3(.146, .063, .056), district(m, 1610., 2440.));
	tint = mix(tint, vec3(.097, .034, .128), district(m, 2440., 3290.));
	tint = mix(tint, vec3(.188, .114, .097), district(m, 3290., 4140.));
	tint = mix(tint, vec3(.026, .089, .105), district(m, 4140., 5010.));
	tint = mix(tint, vec3(.093, .052, .178), district(m, 5010., 6240.));
	tint = mix(tint, vec3(.067, .163, .214), district(m, 6860., 7680.));
	tint = mix(tint, vec3(.241, .135, .172), district(m, 7680., 10000.));
	return tint;
}

// Very low light under the shelf cloud, visible along the harbour reach.
const vec3 BREAK = vec3(-.278, .16, -.947);

float backlight(float m) {
	return district(m, 3317., 4050.);
}

float thunder(float t) {
	float k = mod(t, 11.73);
	return exp(-k * 4.1) + .43 * exp(-abs(k - .351) * 13.1);
}

vec3 veiling(vec3 c, vec3 veil, float d, float altitude) {
	float base = max(0., d - 17.);
	float thickness = 1. - exp(-base * (.00137 + .00066 * smoothstep(97., 451., d)));
	float skyline = smoothstep(20., 255., altitude);
	vec3 fog = veil * (1. - .46 * skyline);
	float ground = 1. - smoothstep(-66., -3., altitude);
	fog = mix(fog, veil.bgr * vec3(1., .542, .531), ground * .25);
	return mix(c, fog, clamp(thickness + ground * .17, 0., 1.));
}
