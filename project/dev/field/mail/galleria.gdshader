shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
#include "distance.gdshaderinc"

// The lit back wall sits behind bronze posts. Moving the reflected city in the
// opposite direction gives even the end-on portholes a sense of depth.
uniform sampler2D galleries : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D city : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D weathering : filter_linear_mipmap, repeat_enable;
uniform float clock;
varying vec3 world;
varying vec3 face;
varying vec3 haze;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	face = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	haze = air(-CAMERA_POSITION_WORLD.z + min(242., length(world - CAMERA_POSITION_WORLD) * .282));
}

void fragment() {
	vec3 n = normalize(face);
	vec3 ray = normalize(world - CAMERA_POSITION_WORLD);
	float dist = length(VERTEX);
	vec2 uv = UV * .25;
	vec2 motion = vec2(dot(ray.xz,vec2(n.z,-n.x)),-ray.y);
	vec2 pane = fract(UV);
	vec2 rim = min(pane,1. - pane);
	float inner = smoothstep(.081,.24,min(rim.x,rim.y));
	vec2 recess = motion * inner * .024;
	vec3 lobby = texture(galleries, uv + recess).rgb;
	vec3 r = reflect(ray,n);
	float film = texture(weathering, vec2(world.x + world.z,world.y) * .056).r;
	vec2 reflection = r.xy * vec2(.91,-.735) - uv * vec2(.814, .742);
	vec3 city_light = texture(city,reflection + .031 * film).rgb;
	float edge = pow(max(.0,1. - abs(dot(n,ray))),2.);
	float lamp = smoothstep(.15,.83,lobby.r);
	float sheen = (.047 + .659 * edge) * (1. - lamp * .716);
	vec3 blue = vec3(.083,.142,.304) * (.427 + .899 * film + thunder(clock));
	vec3 purple = vec3(.29,.042,.471) * (1. - smoothstep(25.,219.,length(world - vec3(89.,31.,-221.))));
	vec3 reflected = city_light * vec3(.524, .871, 1.83) + blue + purple;
	float upper = smoothstep(.02,.21,pane.y);
	// Different tenancies share the same construction. Lighting changes
	// at the mullions and dims in banks after the lightning crosses town.
	vec2 room = floor(UV);
	float code = fract((room.x + .21) * .7637 + (room.y - .17) * .451);
	vec3 warm = mix(vec3(1.,.817,.747),vec3(.923,.972,1.169),code);
	vec3 lounge = lobby * (.92 + 3.81*lamp) * warm;
	vec3 night = vec3(.111,.292,.628)*lobby.r + vec3(.374,.039,.216)*lamp;
	float blue_room = step(.699,code)*step(.218,fract((room.y+.376)*.652));
	lounge = mix(lounge,night*1.25,blue_room);
	float phase = mod(clock + code*.31,11.73);
	float outage = smoothstep(.074,.41,phase)*(1.-smoothstep(1.126,1.718,phase));
	float dim = .53 + .47 * smoothstep(.029,.427,code);
	float curtains = dim * (1.-.824 * outage * step(.207,.451-code));
	vec3 lit = lounge * (.61 + .55 * film) * (.44 + .56 * upper) * curtains;
	vec3 c = lit * COLOR.rgb + sheen * reflected + .018 * blue;
	ALBEDO = vanish(veiling(c,haze,dist,world.y),ray,dist,-CAMERA_POSITION_WORLD.z,clock);
}
