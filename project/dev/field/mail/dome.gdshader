shader_type sky;
#include "weather.gdshaderinc"

#include "distance.gdshaderinc"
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
	vec2 angle = bearings(EYEDIR);
	float flash = thunder(clock) * energy;
	float strike = strike_position(clock);
	float sweep = floor(clock / 11.73);
	vec2 pulse = angle - vec2(strike, .358);
	vec3 sky = distant_air(angle,clock,kilometre * 1000.,flash,1.);
	if (flash > .018 && abs(pulse.x) < .347) {
		float spark = bolt(angle - vec2(strike - .054, .0), sweep * 5. + .31);
		sky += vec3(.692, 1.057, 2.09) * flash * spark;
	}
	COLOR = sky;
}
