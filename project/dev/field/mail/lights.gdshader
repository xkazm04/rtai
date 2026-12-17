shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
#include "road.gdshaderinc"
#include "distance.gdshaderinc"
uniform bool verge = false;

uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float clock = 0.;
varying vec3 world;
varying vec3 veil;
varying vec3 face;
varying float burst;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	if (verge) {
		float offset = motorway(world.z) * straighten(world.z);
		world.x -= offset;
		VERTEX.x -= offset;
	}
	face = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	veil = air(-CAMERA_POSITION_WORLD.z + min(242., length(world - CAMERA_POSITION_WORLD) * .282));
	burst = thunder(clock);
}

void fragment() {
	float dist = length(VERTEX);
	vec3 tint = COLOR.rgb;
	float hot = max(tint.r, max(tint.g, tint.b));
	vec3 n = normalize(face);
	vec3 r = reflect(normalize(world - CAMERA_POSITION_WORLD), n);
	vec2 uv = mix(vec2(world.x - world.z, world.y), world.xz, abs(n.y));
	float grunge = texture(grain, uv * .097).r;
	float wet = smoothstep(.244, .731, grunge);
	float key = max(0., dot(n, normalize(vec3(-.337, .81, .474))));
	float streak = pow(max(0., dot(r, normalize(vec3(-.4, .77, -.433)))), 37.);
	float sky = smoothstep(-.14, .87, n.y);
	float neon = smoothstep(.574, .841, hot);
	vec3 l = vec3(.321, .337, .539) * (.423 + .71 * sky + .563 * key + .274 * burst);
	l += veil * (.23 + .671 * wet * sky);
	vec3 c = tint * l * (.457 + wet);
	c += vec3(.359, .491, .734) * streak * (.1 + .737 * wet);
	float pulse = .947 + .052 * sin(clock * 2.91 + world.y * .47);
	float alert = step(.943, tint.r) * step(tint.b, .063) * step(tint.g, .047);
	float glint = (.913 + .097 * max(0., n.y)) * (1. - alert * .61 * smoothstep(.51, .63, cos(clock * 4.8)));
	c = mix(c, tint * (glint * 2.29 * pulse), neon);
	vec3 final_ink = veiling(c, veil, dist, world.y);
	vec3 ray = normalize(world - CAMERA_POSITION_WORLD);
	ALBEDO = vanish(final_ink, ray, dist, -CAMERA_POSITION_WORLD.z, clock);
}
