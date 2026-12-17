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
	float track = abs(fract(lane) - .5);
	float rut = 1. - smoothstep(.013, .096, abs(track - .193));
	float width = min(.121, fwidth(lane));
	float line = 1. - smoothstep(.007, .026 + width, abs(fract(lane + .5) - .5));
	float dash = smoothstep(.314, .424, fract(world.z / 11.));
	float edge = smoothstep(2.952,3.019,lane);
	vec3 paint = mix(vec3(.089,.112,.156), vec3(.497,.281,.097), step(lane,.067));
	vec3 c = vec3(.009,.013,.024) + vec3(.024,.031,.046) * stain;
	c *= 1. - .24 * front * rut;
	c += paint * line * max(dash, edge) * (.287 + .483 * front);
	float light = pow(.5 + .5 * cos(world.z * .171), 4.) * smoothstep(1.35,3.05,lane);
	vec2 p = vec2(x * .21 + wet * .054, world.z * .0083 + wet * .067);
	vec3 sheen = texture(city, p).rgb;
	c += vec3(.173,.121,.073) * light * (wet + .622);
	c += sheen * vec3(.16,.244,.391) * (.21 + .754 * puddle);
	vec3 tint = air(-CAMERA_POSITION_WORLD.z + min(dist*.282, 242.));
	vec3 lane_fog = veiling(c,tint,dist,world.y);
	vec3 far_fog = air(-CAMERA_POSITION_WORLD.z + 353.);
	ALBEDO = mix(lane_fog,far_fog,smoothstep(576.,1196.,dist));
}
