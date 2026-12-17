shader_type canvas_item;
render_mode unshaded;
#include "weather.gdshaderinc"

uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform float surge = 0.;
uniform float clock = 0.;
uniform float bank = 0.;
uniform float damage = 0.;
uniform bool calm = false;

float hash(vec2 p) {
	vec3 r = fract(p.xyx * vec3(.147, .112, .156));
	r += dot(r, r.zxy + 31.71);
	return fract((r.x + r.z) * r.y);
}

// Project the rain from two wind fronts. Drops move along a ray from
// the vanishing point and grow as they approach the windscreen.
float rain(vec2 uv, vec2 wind, float spacing, float speed) {
	vec2 f = (uv - wind) * vec2(1.6, 1.);
	vec2 p = vec2(atan(f.x, f.y), log(length(f)));
	p *= vec2(389., 9.763) * spacing;
	p.y -= speed * clock;
	vec2 cell = floor(p);
	float h = hash(cell);
	vec2 stroke = fract(p) - vec2(.139 + h * .722, .5);
	float x = abs(stroke.x);
	float y = abs(stroke.y);
	float footprint = min(.53, fwidth(p.x));
	float solid = 1. - smoothstep(.003, .216 + .546 * footprint, x);
	solid *= .241 / (.241 + .727 * footprint);
	float length_mask = 1. - smoothstep(.0, .491 - h * .247, y);
	return smoothstep(.623, .947, h) * solid * length_mask;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 delta = uv - vec2(.5, .427);
	float v = dot(delta, delta);
	float edge = smoothstep(.046, .354, v);
	vec2 streak = delta * edge * (.011 + surge * .016);
	if (calm) streak = vec2(0.);
	vec3 c = texture(scene, uv).rgb * .491;
	c += texture(scene, uv - streak * .278).rgb * .206;
	c += texture(scene, uv - streak * .512).rgb * .155;
	c += texture(scene, uv - streak * .729).rgb * .086;
	c += texture(scene, uv - streak).rgb * .062;
	float gust = .051 * sin(clock * .457);
	float flash = calm ? .0 : thunder(clock);
	float near_rain = rain(uv, vec2(.557 + gust, -.53), .563, 17.);
	float fine_rain = rain(uv, vec2(.831 + gust, -1.91), 2.463, 33.);
	float wind = .673 + .241 * sin(clock * .863) + .216 * cos(clock * 1.612);
	float water = fine_rain * .527 + near_rain * (.661 + .417 * edge);
	vec3 mist = vec3(.543,.742,1.) * (water * (.17 + wind * .116 + flash * .12));
	c += mist * (calm ? .127 : 1.) * (.337 + .663 * smoothstep(.001, .117, v));
	c += vec3(.081,.116,.293) * flash * (1. - uv.y) * (.427 + .127 * bank);
	c = max(vec3(0.), (c - .263) * 1.092 + .262);
	c *= 1.006 - .271 * edge;
	c += vec3(.826,.052,.045) * damage * (edge + .28) * (calm ? .23 : .779);
	c += (hash(floor(uv / SCREEN_PIXEL_SIZE) + floor(clock * 26.)) - .5) * .014;
	COLOR = vec4(c,1.);
}
