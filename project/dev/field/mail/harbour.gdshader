shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D city : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float clock = 0.;
uniform float travel = 0.;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

void fragment() {
	vec3 v = normalize(world - CAMERA_POSITION_WORLD);
	float d = length(VERTEX);
	vec2 wave = world.xz * vec2(.0071,.041);
	float b = texture(grain, wave + clock * .005).r - .48;
	float ripple = texture(grain, wave * 2.384 - clock * .012).g - .48;
	float rough = b + .46 * ripple;
	vec3 reflection = reflect(v, normalize(vec3(rough * .141, 1., ripple * .217)));
	vec2 uv = vec2(.5 + reflection.x * .329,.948 - reflection.y * 1.48);
	vec3 sky = texture(clouds, uv).rgb * vec3(.51, .797, 1.1);
	vec3 tint = air(-travel + 219.);
	vec2 street = vec2((world.x - v.x * 17.) * .0139 + .036 * rough, world.z * .00181 - .04 * ripple);
	vec3 shore = texture(city, street).rgb;
	float depth = smoothstep(13., 119., abs(world.x));
	float light = smoothstep(.47, .93, rough + .52) * (.313 + depth);
	vec3 c = sky * (.176 + .446 * depth) + shore * vec3(1.,.817,.761) * light;
	c += tint * (.163 + .28 * smoothstep(.0, .61, rough + .184));
	c *= .392 + .307 * depth;
	float flare = abs(reflection.x-BREAK.x) + .21 * abs(reflection.y-BREAK.y);
	float cloud = smoothstep(.11,.64,rough + .131);
	c += vec3(1.924,.739,.224) * backlight(-travel) * exp(-15.*flare) * (.147+cloud);
	c += vec3(.068,.025,.009) * backlight(-travel) * sky.r;
	vec3 shore_fog = air(-travel + min(242., d * .282));
	vec3 deck = veiling(c,shore_fog,d,world.y);
	ALBEDO = mix(deck, tint, smoothstep(562., 1041., d));
}
