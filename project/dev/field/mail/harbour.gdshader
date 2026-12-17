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

// Sample an opposite bank with a reflected view ray. The moving ripples
// shear the reflected floors and lamps while the quays hold their position.
vec3 waterfront(vec3 r, float ripple, float distance_m) {
	float across = max(.077,abs(r.x));
	float span = max(.0,108. - world.x * sign(r.x));
	float travel_m = span/across;
	vec3 hit = world + r*travel_m;
	float visible = smoothstep(-64.,-37.,hit.y) * (1.-smoothstep(68.,159.,hit.y));
	visible *= (1.-smoothstep(327.,587.,travel_m)) * (1.-smoothstep(340.,661.,distance_m));
	vec2 panes = hit.zy * vec2(.0071,-.0056);
	vec3 rooms = textureLod(city,panes+vec2(.004,.023)*ripple,2.67).rgb;
	float pilaster = fract(hit.z/58.);
	float color = step(.0,sin(floor(hit.z/58.)*2.731));
	float glints = exp(-abs(pilaster-.64)*38.);
	vec3 lights = mix(vec3(.911,.311,.069),vec3(.039,.368,.691),color);
	float t = clamp(.561+ripple,.0,1.);
	return visible * t * (rooms * vec3(1.47,1.311,1.44) + lights*glints*.48);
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
	c *= .461 + .326 * depth;
	c += waterfront(reflection, rough, d) * (.48 + .77*depth);
	float slant = pow(max(.0,dot(reflection,normalize(vec3(-.37,.337,-.834)))),36.);
	c += vec3(.247,.341,.571) * slant * depth * smoothstep(.044,.481,rough+.103);
	float flare = abs(reflection.x-BREAK.x) + .21 * abs(reflection.y-BREAK.y);
	float cloud = smoothstep(.11,.64,rough + .131);
	c += vec3(1.924,.739,.224) * backlight(-travel) * exp(-15.*flare) * (.147+cloud);
	c += vec3(.068,.025,.009) * backlight(-travel) * sky.r;
	vec3 shore_fog = air(-travel + min(242., d * .282));
	vec3 deck = veiling(c,shore_fog,d,world.y);
	ALBEDO = mix(deck, tint, smoothstep(562., 1041., d));
}
