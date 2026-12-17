shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
#include "distance.gdshaderinc"

uniform sampler2D offices : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hotel : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mill : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone : filter_linear_mipmap, repeat_enable;
uniform float clock = 0.;
varying vec3 world;
varying vec3 veil;
varying vec3 azimuth;
varying float identity;
varying float burst;
varying vec2 arc;

float hash(vec2 p) {
	vec3 r = fract(p.xyx * vec3(.1031, .11369, .13787));
	r += dot(r, r.yzx + 19.19);
	return fract((r.x + r.y) * r.z);
}

// Offices are fitted with bronze fins. Shade each pane independently, but
// phase the outage per floor to avoid sparkling specks on the distant shore.
vec3 grids(vec3 c, vec2 uv, vec2 footprint, float id, float range_m, float edge, float flash) {
	vec2 bay = uv * vec2(20.,11.);
	vec2 d = abs(fract(bay + .5) - .5);
	vec2 pixel = min(vec2(.6), footprint * vec2(20.,11.) * .62);
	vec2 frame = 1. - smoothstep(vec2(.006,.014),vec2(.042,.065) + pixel,d);
	frame *= vec2(.05,.074) / (vec2(.05,.074) + pixel);
	float lintel = 1. - smoothstep(.032,.137 + pixel.y,d.y);
	float glaze = 1. - smoothstep(143.,372.,range_m);
	vec3 strip = vec3(.064,.087,.153) * (.367 + edge * 1.37 + .477 * flash);
	float catch_light = (1. - smoothstep(.01,.066 + pixel.x,d.x)) * (.19 + .51 * edge);
	c *= 1. - .36 * lintel * glaze;
	c = mix(c, strip, max(frame.x, frame.y) * glaze * .82);
	vec2 room = floor(bay);
	float blue = hash(room + id * 1.327);
	float lit = smoothstep(.82,.98,blue);
	vec3 lamps = mix(vec3(.096,.227,.793),vec3(.39,.119,.796),hash(vec2(room.y,id)));
	float grad = 1. - smoothstep(.09,.47, abs(fract(bay.y)-.296));
	c += lamps * lit * grad * .36 * (1.-.86 * max(frame.x,frame.y)) * glaze;
	c += catch_light * strip * glaze * .312;
	return c;
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	identity = hash(MODEL_MATRIX[3].xz);
	arc = VERTEX.xz;
	azimuth = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	veil = air(-CAMERA_POSITION_WORLD.z + min(242., length(world - CAMERA_POSITION_WORLD) * .282));
	burst = thunder(clock);
}

void fragment() {
	vec3 n = normalize(azimuth);
	vec3 ray = normalize(world - CAMERA_POSITION_WORLD);
	float dist = length(VERTEX);
	vec2 p = vec2(dot(world.xz, vec2(n.z, -n.x)), -world.y);
	float id = identity;
	if (COLOR.b > .36) {
		p.x = atan(arc.x, arc.y) * 22.;
	}
	vec2 proj = p * vec2(.0214, .0245);
	float code = COLOR.r;
	float hotel_wall = step(.324, code) * (1. - step(.714, code));
	float plant = step(.714, code);
	float office = 1. - hotel_wall - plant;
	proj *= 1. + vec2(.174, .068) * id;
	vec2 uv = proj + vec2(id, -id * .123);
	float course = floor(uv.y);
	uv.x += hash(vec2(course, id)) * .744;
	vec2 dx = dFdx(proj);
	vec2 dy = dFdy(proj);
	vec3 room;
	if (plant > .5) {
		room = textureGrad(mill, uv, dx, dy).rgb * vec3(1.241, .974, .819);
	} else if (hotel_wall > .5) {
		room = textureGrad(hotel, uv, dx, dy).rgb;
		room *= mix(vec3(.146, .211, .317), vec3(.89, .746, .668), smoothstep(.33, .71, room.r));
	} else {
		room = textureGrad(offices, uv, dx, dy).rgb;
	}
	float floor_seed = hash(vec2(floor(uv.y * 11.), id * 2.71));
	float lights = smoothstep(.05, .524, room.r);
	float diffuse = .341 + .216 * max(0., n.x) + .157 * id;
	vec3 light_color = mix(vec3(1.56,1.131,.831), vec3(.332,1.46,3.54), smoothstep(.41,.772,id * .73 + floor_seed * .417));
	float patch = hash(vec2(course, id + 2.83));
	float terrace = step(.371,patch);
	vec3 rooms = mix(light_color,vec3(1.471,.651,.684),terrace * .38);
	room *= mix(vec3(.86,.95,1.29), rooms, lights * office);
	float phase = mod(clock - .37 * patch - id * .421, 11.73);
	float outage = smoothstep(.127,.59,phase) * (1.-smoothstep(1.27,2.48,phase));
	float bank = smoothstep(.43,.64,id+patch*.317);
	room *= 1. - outage * bank * .807 * lights;
	vec3 film = texture(stone, p * vec2(.068, .043)).rgb;
	float patina = 1.21 - film.r * .493;
	vec3 r = reflect(ray, n);
	vec2 reflected = p * vec2(-.017, .015) + r.xy * vec2(1.21, 1.84) + .0006 * world.z;
	vec3 panes = texture(offices, reflected + .084 * (film.r - .43)).rgb;
	float edge = pow(max(.0, 1. - abs(dot(n, ray))), 2.45);
	float floor_glow = smoothstep(-42., 26., world.y);
	vec3 incoming = mix(veil * .57, vec3(.029, .054, .187), .673);
	incoming += vec3(.089, .146, .377) * burst;
	float reflection = (1. - lights * .682) * (.077 + edge * .617) * (.136 + .864 * office);
	vec3 c = room * (diffuse + (.883 + .893 * patch + .817 * floor_seed) * lights) * patina;
	c += (incoming * (.194 + .936 * floor_glow) + panes * vec3(.631, .851, 2.11)) * reflection;
	vec2 footprint = abs(dx) + abs(dy);
	if (office > .5) {
		c = grids(c,uv,footprint,id,dist,edge,burst);
	}
	float height = smoothstep(.0,83.,world.y);
	float aisle = smoothstep(.33,.9,hash(vec2(floor(uv.x*2.),id)));
	float bank_light = min(.22,smoothstep(164.,511.,dist) * .32);
	c += vec3(.047,.154,.483) * height * aisle * edge * (.37 + burst * .47);
	c *= 1. - .052 * smoothstep(87., 312., dist) + bank_light;
	c *= mix(.637, 1., floor_glow);
	float roof = smoothstep(.31, .75, abs(n.y));
	c = mix(c, vec3(.034, .053, .087) * patina, roof);
	float marque = 1. - smoothstep(26., 127., length(world - vec3(89.,31.,-221.)));
	c += vec3(.182,.024,.293) * marque * marque * (.4 + .67 * film.r);
	float carp = length(world-vec3(-54.5,10.27,-2676.));
	float bird = length(world-vec3(54.5,10.27,-3003.));
	float halo = 1. - smoothstep(13.,112.,min(carp,bird));
	vec3 mural = mix(vec3(.483,.078,.147),vec3(.041,.277,.521),step(bird,carp));
	c += mural * (.231 + .532*edge) * halo * halo;
	vec3 final_ink = veiling(c, veil, dist, world.y);
	ALBEDO = vanish(final_ink, ray, dist, -CAMERA_POSITION_WORLD.z, clock);
}
