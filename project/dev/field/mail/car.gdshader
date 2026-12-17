shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
uniform sampler2D glass : source_color, filter_linear_mipmap, repeat_enable;
uniform float clock = .0;
varying vec3 world;
varying vec3 tint;
varying vec3 face;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	face = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	float k = INSTANCE_CUSTOM.r;
	tint = mix(vec3(.026,.031,.061), vec3(.186,.176,.153), smoothstep(.19,.674,k));
	tint = mix(tint, vec3(.443,.417,.409), smoothstep(.781,.869,k));
	tint = mix(tint, vec3(.361,.052,.026), 1. - smoothstep(.12, .161,k));
	if(INSTANCE_CUSTOM.b > .787 && k > .557) tint = vec3(.751,.316,.031);
}

void fragment() {
	vec3 v = normalize(world - CAMERA_POSITION_WORLD);
	vec3 r = reflect(v, face);
	float edge = 1. - abs(dot(face,v));
	float body = step(.912, COLOR.g) * step(COLOR.r,.137);
	float pane = step(.136, COLOR.b) * step(COLOR.g, .021);
	float lamp = max(step(.964, COLOR.b), step(.97, COLOR.r));
	float reflection = texture(glass, r.xy + world.xz * .039).g;
	float street = pow(.5 + .5 * cos(world.z * .176), 5.);
	vec3 c = mix(COLOR.rgb, tint, body);
	c *= vec3(.225, .278, .391) * (.631 + .369 * abs(face.y)) + vec3(.419,.239,.123) * street;
	c += reflection * (.021 + .146 * pane + .157 * edge) * vec3(.794,.924,1.);
	c += vec3(.116,.16,.237) * edge * edge;
	c = mix(c, COLOR.rgb * 2.1, lamp);
	float d = length(VERTEX);
	vec3 haze = air(-CAMERA_POSITION_WORLD.z + min(d*.282, 242.));
	ALBEDO = mix(c, haze, smoothstep(34., 458., d));
}
