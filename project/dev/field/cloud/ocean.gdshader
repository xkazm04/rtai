shader_type sky;
uniform sampler2D seascape : source_color, filter_linear_mipmap, repeat_disable;

uniform bool evening = false;

// At dusk the water keeps the cobalt hue while upper clouds turn gold
// at their edges. The light source has a fixed bearing during camera rolls.
vec3 sundown(vec3 sky, float elevation, float bearing, float y) {
	vec2 radial = vec2(bearing-.432,elevation-.037);
	float radius = length(radial);
	float high = smoothstep(.024,.286,elevation);
	float mist = 1. - smoothstep(.10,.305,abs(elevation));
	float sea = smoothstep(.511,.637,y);
	float disc = 1. - smoothstep(.029,.031,radius);
	float glow = exp2(-radius*9.3);
	float white = smoothstep(.17,.99,sky.g);
	vec3 violet = vec3(.113,.023,.276) + vec3(.293,.153,.456)*sky;
	vec3 coral = vec3(.963,.276,.104)*mist + vec3(.163,.036,.096);
	vec3 heated = mix(coral,violet, .148+.861*high);
	heated = mix(heated,vec3(1.,.795,.576),white);
	heated += glow * vec3(1.,.71,.314);
	heated += disc * vec3(2.4,2.,1.44);
	vec3 water = sky * vec3(.71,.466,.72) + vec3(.093,.023,.113);
	return mix(heated,water,sea);
}

// The sea is far below the mail wing. Keep the horizon steady while the
// physical carrier and the camera bank independently in front of it.
void sky() {
	float theta = atan(EYEDIR.x, -EYEDIR.z);
	float base = asin(clamp(EYEDIR.y,-1.,1.));
	vec2 uv = vec2(.419 + theta*.647, .436 - base*1.191);
	uv.x = 1. - abs(mod(uv.x,2.)-1.);
	vec3 plate = texture(seascape,uv).rgb;
	vec3 zenith = vec3(.012,.061,.419);
	float ray = atan(theta-.362, .407-base);
	float shafts = .31+.16*sin(56.*ray) + .21*sin(33.*ray) + .11*cos(98.*ray);
	float sheen = smoothstep(-.292,.486,theta) * smoothstep(.031,.37,base);
	plate += vec3(.34,.257,.206) * sheen * max(0.,shafts);
	plate = mix(zenith,plate,smoothstep(-.074,.042,uv.y));
	COLOR = mix(plate,vec3(.043,.185,.633),smoothstep(.927,1.08,uv.y));
	if (evening) {
		COLOR = sundown(plate,base,theta,uv.y);
	}
}
