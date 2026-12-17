shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
#include "road.gdshaderinc"

uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D city : source_color, filter_linear_mipmap, repeat_enable;
uniform float clock = 0.;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float offset = motorway(world.z) * straighten(world.z);
	VERTEX.x -= offset;
	world.x -= offset;
}

void fragment(){
	float x = world.x - motorway(world.z) * (1. - straighten(world.z));
	float lane = abs(x) / 4.21;
	float dist = length(VERTEX);
	float front = 1. - smoothstep(73.,211.,dist);
	vec2 uv = vec2(x, world.z);
	float stain = texture(grain, uv * .097).r;
	float wet = texture(grain, uv * vec2(.474, .143) + clock * .002).r;
	float puddle = smoothstep(.246, .712, stain);
	float grit = texture(grain, uv * vec2(.177, .912)).r;
	float rain = smoothstep(.27,.71,grit);
	float track = abs(fract(lane) - .5);
	float rut = 1. - smoothstep(.013, .096, abs(track - .193));
	float width = min(.121, fwidth(lane));
	float line = 1. - smoothstep(.007, .026 + width, abs(fract(lane + .5) - .5));
	float dash = smoothstep(.314, .424, fract(world.z / 11.));
	float edge = smoothstep(2.952,3.019,lane);
	vec3 paint = mix(vec3(.089,.112,.156), vec3(.497,.281,.097), step(lane,.067));
	vec3 c = vec3(.006,.009,.021) + vec3(.019,.024,.044) * stain;
	c *= 1. - .24 * front * rut;
	c += paint * line * max(dash, edge) * (.287 + .483 * front);
	float light = pow(.5 + .5 * cos(world.z * .170739), 5.) * smoothstep(1.34,3.12,lane);
	float guide = 1. - smoothstep(.012,.049+width,abs(lane-2.946));
	vec2 ripple = vec2(wet,grit) - .47;
	float slush = clamp(.13 + puddle*.78 + rain*.28 - rut*.52,0.,1.);
	vec2 p = vec2(x * .126 + wet * .064, world.z * .0073 + wet * .031);
	vec3 sheen = texture(city, p).rgb;
	c += vec3(.461,.235,.082) * light * (.11 + 1.41 * slush);
	c += sheen * vec3(.276,.394,.682) * (.09 + .993 * slush);
	vec3 sky = texture(city, vec2(x*.218 + .41,world.z*.00219) + ripple*.035).rgb;
	c += sky * vec3(.151,.169,.397) * slush * (.23 + thunder(clock));
	c += vec3(.127,.131,.184) * guide * (.47 + rain);
	c += vec3(.063,.076,.157) * (.17 + rain) * (.24 + slush) * thunder(clock);
	c += vec3(.257,.017,.051) * smoothstep(2.61,3.23,lane) * (1.-light) * slush;
	vec3 tint = air(-CAMERA_POSITION_WORLD.z + min(dist*.282, 242.));
	vec3 lane_fog = veiling(c,tint,dist,world.y);
	vec3 far_fog = air(-CAMERA_POSITION_WORLD.z + 353.);
	ALBEDO = mix(lane_fog,far_fog,smoothstep(576.,1196.,dist));
}
