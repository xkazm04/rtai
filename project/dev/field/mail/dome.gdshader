shader_type sky;
#include "weather.gdshaderinc"

uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_disable;
uniform float clock = 0.;
uniform float kilometre = .0;
uniform float energy = 1.;

float hash(vec2 p) {
	vec3 z = fract(p.xyx * vec3(.1031, .11369, .13787));
	z += dot(z, z.yzx + 19.19);
	return fract((z.x + z.y) * z.z);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3. - 2. * f);
	return mix(mix(hash(i), hash(i + vec2(1., 0.)), f.x),
		mix(hash(i + vec2(0., 1.)), hash(i + 1.), f.x), f.y);
}
float shift(float v, float code) {
	return .051 * noise(vec2(v * 14., code)) + .019 * noise(vec2(v * 43., .7)) +
		.015 * noise(vec2(v * 121., .3)) + .005 * noise(vec2(v * 411., .1));
}
float fork(vec2 uv, float k) {
	float d = abs(uv.x - shift(uv.y, k));
	return 1.31 * (1. - smoothstep(.00041, .00181, d)) + .29 * exp(-d * 106.);
}
float bolt(vec2 uv, float k) {
	float y = .317;
	float join = shift(y, k) - shift(y, k + 1.);
	float flash = fork(uv, k);
	float leg = fork(vec2(uv.x - join - (y - uv.y) * .713, uv.y), k + 1.);
	flash += leg * .47 * (1. - step(y, uv.y)) * smoothstep(.165, .299, uv.y);
	return flash * smoothstep(.068, .211, uv.y) * (1. - smoothstep(.39, .468, uv.y));
}

void sky() {
	vec2 angle = vec2(atan(EYEDIR.x, -EYEDIR.z), asin(clamp(EYEDIR.y, -1., 1.)));
	float m = kilometre * 1000.;
	vec3 haze = air(m + 353.);
	vec2 uv = vec2(.584 + angle.x * .413, .926 - angle.y * 1.38);
	uv.x += sin(clock * .066) * .082;
	vec3 stack = textureLod(clouds, uv, .1).rgb;
	vec3 light = normalize(haze + .005) * 1.37 + vec3(.34, .27, .29);
	float dawn = district(m, 3210., 4300.);
	float fire = district(m, 1530., 2400.);
	float sweep = floor(clock / 11.73);
	float strike = cos(sweep * PI) * (.108 + .116 * sin(sweep * 3.73));
	vec2 pulse = angle - vec2(strike, .358);
	float flash = thunder(clock) * energy;
	float beam = flash * exp(-length(pulse) * 10.);
	vec3 atmosphere = stack * light * (.74 + dawn * .39 + beam * 1.26);
	atmosphere += vec3(.916, .283, .035) * dawn * exp(-abs(angle.y - .081) * 10.);
	atmosphere += vec3(.462, .124, .023) * fire * exp(-abs(angle.y - .08) * 13.);
	vec3 sky = mix(haze, atmosphere, smoothstep(-.02, .113, angle.y));
	if (flash > .018 && abs(pulse.x) < .347) {
		float spark = bolt(angle - vec2(strike - .054, .0), sweep * 5. + .31);
		sky += vec3(.692, 1.057, 2.09) * flash * spark;
	}
	sky += vec3(.113, .227, .527) * beam;
	COLOR = sky;
}
