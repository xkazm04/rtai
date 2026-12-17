// The last span of fog blends to the same mountains and thunderhead as the
// sky. This keeps silhouettes intact where the far plane cuts a high-rise.
uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_disable;

vec2 bearings(vec3 ray) {
	return vec2(atan(ray.x, -ray.z), asin(clamp(ray.y, -1., 1.)));
}

float ridge(float x, float shoulder) {
	float h = .028 * sin(x * 5.67) * sin(x * 2.441);
	h += .016 * sin(x * 13.47 + 4.68 * sin(x * 2.417));
	h += .008 * sin(x * 21.67 + 2.173 * cos(x * 15.37));
	h += .003 * sin(x * 94.2 + 2.91 * cos(x * 19.73));
	return h + shoulder;
}

float strike_position(float t) {
	float sweep = floor(t / 11.73);
	return cos(sweep * PI) * (.108 + .116 * sin(sweep * 3.73));
}

vec3 afterglow(vec2 angle, vec3 stack, float day, float clear) {
	vec2 d = angle - vec2(-.284,.161);
	float fog = length(d);
	float band = length(d * vec2(.46,2.1));
	float disc = (1. - smoothstep(.015,.018,fog)) * smoothstep(.0,.017,stack.r);
	float halo = exp(-12.*fog) * (.271 + 1.91 * stack.r);
	vec3 fog_light = vec3(.939,.231,.029) * exp(-band * 10.1);
	vec3 corona = vec3(1.69,.783,.279) * halo;
	return day * (fog_light + corona + vec3(1.578,1.187,.827)*disc*clear);
}

vec3 distant_air(vec2 angle, float t, float m, float flash, float clear) {
	vec3 haze = air(m + 353.);
	float pan = .496 + .132 * cos(t * .162 + .77) - .082 * sin(t * .064);
	vec2 uv = vec2(pan + angle.x * .421, .926 - angle.y * (1.378 + .151 * sin(t * .183)));
	vec3 stack = textureLod(clouds, uv, .13).rgb;
	vec3 light = normalize(haze + .005) * 1.37 + vec3(.34, .27, .29);
	float dawn = district(m, 3210., 4300.);
	float fire = district(m, 1530., 2400.);
	vec2 pulse = angle - vec2(strike_position(t), .358);
	float beam = flash * exp(-length(pulse) * 10.);
	vec3 atmosphere = stack * light * (.74 + dawn * .39 + beam * 1.26);
	atmosphere += vec3(.861, .276, .035) * dawn * exp(-abs(angle.y - .081) * 10.);
	atmosphere += vec3(.482, .124, .023) * fire * exp(-abs(angle.y - .08) * 13.);
	vec3 sky = mix(haze, atmosphere, smoothstep(-.02, .113, angle.y));
	float h = max(.0,angle.y);
	float peak = ridge(angle.x + .83, .039);
	float land = ridge(angle.x * 1.41 - .272, .023);
	vec3 mist = haze * (.85 + .34 * cos(angle.x * 17.37));
	float glow = exp(-abs(angle.y-.034)*41.);
	sky = mix(sky, mix(mist, sky, .43), 1. - smoothstep(peak - .002,peak+.001,h));
	sky = mix(sky, mix(haze*.74,sky,.518), 1. - smoothstep(land - .003, land+.001,h));
	sky += vec3(.136,.071,.047) * glow * (.41 + .347 * sin(angle.x * 27.1));
	sky += vec3(.113, .227, .527) * beam;
	if (dawn > .001) sky += afterglow(angle,stack,backlight(m),clear);
	return mix(haze,sky,smoothstep(-.023,.047,angle.y));
}

vec3 vanish(vec3 c, vec3 ray, float dist, float m, float t) {
	if (dist > 893.) {
		vec3 background = distant_air(bearings(ray), t, m, thunder(t), smoothstep(1221.,1282.,dist));
		float opacity = 1. - smoothstep(893.,1266.,dist);
		return mix(background,c,opacity);
	}
	return c;
}
