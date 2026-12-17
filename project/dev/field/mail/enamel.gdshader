shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"

uniform sampler2D skin : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D city : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 trim = vec2(.0);
uniform float pulse = 0.;
uniform float clock = 0.;
uniform float hostile = 0.;
uniform float leader = 0.;
uniform float engine = 0.;
uniform float soot = 0.;
uniform float glare = 1.;
uniform vec4 blast = vec4(0.);
uniform vec4 flood = vec4(0.,0.,2048.,0.);
varying vec3 local;
varying vec3 body_axis;
varying vec3 world;
varying vec3 sky;
varying float burst;
varying float dawn;

void vertex() {
	local = VERTEX;
	body_axis = NORMAL;
	// Rotate the hinged rear panel about the 86.7% chord station. The
	// rudders, hinge covers and base of the engine remain on the fixed skin.
	float station = (abs(local.x)-.631)/5.109;
	float hinge = mix(-2.31 + station*3.952, 1.343 + .726*station, .867);
	if (hostile < .5 && station > .232 && local.z > hinge) {
		float solid = smoothstep(.232,.419,station)*(1.-smoothstep(.844,.971,station));
		float deflection = solid*clamp(trim.y*.27 + trim.x*.418*sign(local.x)-.047,-.571,.713);
		float cs = cos(deflection);
		float sn = sin(deflection);
		mat2 swing = mat2(vec2(cs,-sn),vec2(sn,cs));
		vec2 pivot = vec2(station*.115, hinge);
		VERTEX.yz = pivot + swing*(VERTEX.yz - pivot);
		NORMAL.yz = swing*NORMAL.yz;
	}
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	sky = air(-CAMERA_POSITION_WORLD.z);
	burst = thunder(clock) * glare;
	dawn = backlight(-CAMERA_POSITION_WORLD.z);
}

float tooling(vec3 p) {
	vec3 weight = pow(abs(normalize(body_axis)), vec3(5.));
	weight /= max(.001, weight.x + weight.y + weight.z);
	vec2 wing = vec2(abs(p.x) - .56, p.z - abs(p.x) * .211 + .683);
	vec3 plate = vec3(texture(skin, p.zy * .531 + .091).r,
		texture(skin, wing * .511).r, texture(skin, p.xy * .511).r);
	return dot(plate, weight);
}

vec3 reflection(vec3 r, float k) {
	float phi = atan(r.x, -r.z);
	float skyward = smoothstep(.081, .274, r.y);
	vec2 uv = vec2(.5 + phi * .151, .947 - r.y * .826);
	vec3 cumulus = texture(clouds, uv).rgb;
	vec2 panel = vec2(phi * 2.67 - world.z * .0031, -r.y * 1.917 + world.y * .023);
	vec3 offices = texture(city, panel + k * .186).rgb;
	float cap = pow(max(.0, dot(r, normalize(vec3(-.386,.604,-.723)))), 26.);
	float rail = pow(max(.0, dot(r, normalize(vec3(.683,.357,-.559)))), 64.);
	float neon = pow(abs(cos(r.z * 18.1 + r.x * 2.76)), 26.);
	vec3 road = vec3(.824, .077, .231) * neon * (1. - smoothstep(-.73, -.18, r.y));
	vec3 street = offices * vec3(1., .974, 1.324) + road;
	vec3 reflection_color = mix(street, cumulus * (1.21 + 1.82 * burst), skyward);
	reflection_color += vec3(.379, .578, 1.377) * cap + vec3(1.472,.644,.226) * rail;
	return reflection_color;
}

// Soft contact at the wing fillet, nacelle seams, fin roots and canopy seal.
float occlusion(vec3 p) {
	float x = abs(p.x);
	float wing = length(vec2((x-1.812)*2.71, (p.y-.125)*3.3));
	float root = length(vec2((x-.811)*2.54,(p.y-.42)*3.6));
	float harness = length(vec2((x-.314)*4.751,(p.y-.614)*6.));
	float fin = abs(x - (.706 + .367*p.y));
	float above = smoothstep(.47, 1.6, p.y);
	float w = 1. - exp(-wing * 1.37) * .68;
	w *= 1. - exp(-root * 1.23) * .77;
	w *= 1. - exp(-harness) * .33;
	float edge = smoothstep(-.36, .51,p.z) * (1. - smoothstep(1.284, 1.627, p.z));
	w *= 1. - .508 * edge * exp(-fin*3.969) * (1. - above);
	return w;
}

vec3 flare(vec3 n, vec3 r, float glass, float ivory, float k) {
	vec3 d = normalize(blast.xyz - world + vec3(.0001));
	vec3 ember = vec3(2.421,.647,.063);
	float spec = pow(max(.0,dot(r,d)), 17.);
	float facing = clamp(dot(n, d) * .54 + .46, .0, 1.);
	float flash = spec * (1.03 + glass * 1.75) + facing * (.19 + .571*ivory);
	float side = .673 + .071 * local.x * sign(d.x);
	float wave = exp(-12. * abs(r.y - d.y) - 6. * abs(r.x - d.x));
	return ember * blast.w * (flash * side + wave * glass) * (.737 + .459 * k);
}

vec3 searchlight(vec3 n,vec3 r, float glass) {
	vec3 d = flood.xyz-world;
	float radius = 4.913 + abs(d.x)*.209;
	float reach = length(vec2(d.z,d.y-abs(d.x)*flood.w));
	float falloff = exp(-reach*reach/(radius*radius));
	float diffuse = max(.0,dot(n,normalize(d)));
	float spec = pow(max(.0,dot(r,normalize(d))),21.);
	return vec3(1.33,.618,.13) * falloff * (.037 + .413*diffuse + spec*(1.021+glass));
}

void fragment() {
	vec3 n = normalize(mat3(INV_VIEW_MATRIX) * NORMAL);
	vec3 v = normalize(CAMERA_POSITION_WORLD - world);
	if (dot(n,v) < .0) n = -n;
	vec3 ink = COLOR.rgb;
	float glass = step(ink.r, .013) * step(.043, ink.b);
	float lamp = step(.987, ink.b) * step(.88, ink.r);
	float stripe = step(.152, ink.r - ink.b);
	float ivory = smoothstep(.36, .694, ink.g);
	float fin = smoothstep(.774, 1.896, local.y);
	float nacelle = 1. - smoothstep(.12, .839, abs(abs(local.x) - 1.132));
	float plate = tooling(local);
	float key = max(0., dot(n, normalize(vec3(.761,.557,-.331))));
	float rain = 1. - smoothstep(.063, .121, abs(plate - .661));
	float groove = 1. - smoothstep(.466, .697, plate);
	float wet_edge = smoothstep(.129,.23,groove) * (1.-smoothstep(.343,.671,groove));
	float skyward = smoothstep(-.329, .892, n.y);
	float fresnel = pow(1. - clamp(dot(n, v), 0., 1.), 3.);
	float pass = .5 + .5 * sin(world.z * .0448 + world.x * .21);
	float lamps = pow(pass, 4.) * clamp(n.x * .5 + .64, .0, 1.);
	vec3 bounced = mix(vec3(.034,.031,.069), vec3(.483,.392,.349), skyward);
	bounced += sky * (.264 + .74 * key);
	bounced += vec3(.094, .117, .347) * (key + fin * .39 + burst * .63);
	bounced += vec3(.341, .122, .025) * lamps;
	float keel = .62 + .38 * smoothstep(.03, .57, local.y);
	float shade = (1. - nacelle * (1. - fin) * .163) * occlusion(local);
	shade *= max(keel, smoothstep(.92, 1.95, abs(local.x)));
	vec3 c = ink * bounced * shade;
	c += ink * stripe * vec3(.614, .42, .112);
	c *= mix(.97, .456 + stripe * .334, hostile);
	c *= 1. + (plate - .675) * .544 - groove * .736;
	vec3 r = reflect(-v,n);
	vec3 reflected = reflection(r, (plate - .671) * (1. - glass));
	float shine = .141 + fresnel * .581 + glass * .653 + rain * .063;
	vec2 beads = local.xz * vec2(4.7,1.14);
	float sheen = texture(skin, beads + .013 * v.xz).g;
	float dew = smoothstep(.71,.928,sheen) * (.227 + .633 * skyward);
	c += vec3(.374,.573,.967) * dew * (.171 + .627 * fresnel + .67 * glass);
	c += reflected * shine * (1. - .587 * stripe) * (1. - .793 * groove);
	c += vec3(.153,.251,.654) * fresnel * (.314 + .438 * ivory);
	float key_rim = max(0., dot(r, normalize(vec3(.384,.346,-.86))));
	float edge_glint = pow(key_rim,51.);
	c += vec3(.83,.927,1.467) * edge_glint * (.479 + burst) * (.651 + .976 * glass);
	float morning = max(.0,dot(n,BREAK));
	float glints = pow(max(.0,dot(r,BREAK)), 37.);
	vec3 rim = vec3(1.671,.557,.114) * (morning*(.041 + fresnel*.571) + glints*(1.337+glass));
	vec3 scatter = vec3(.338,.119,.024) * ink * skyward * (.351 + .661*morning);
	c += (rim + scatter) * dawn * shade * (.444 + .788*plate);
	c += flare(n,r,glass,ivory,plate) * sqrt(shade);
	if (hostile < .5) {
		// Wet seams pick up passing lights at the rail and station clocks.
		float beacon = abs(mod(-world.z + 24., 294.) - 145.);
		float pool = 1.-smoothstep(4.,47.,beacon);
		float off_axis = abs(local.x);
		float turbine = smoothstep(1.43,1.98,local.z)*nacelle;
		float collar = (1.-smoothstep(.012,.053,abs(local.z-1.865)))*nacelle;
		float tooth = pow(max(.0, dot(r, normalize(vec3(-.351,.771,.718)))), 8.);
		c *= 1.-.139*ivory*(1.-key);
		c += vec3(.193,.421,.941)*(pool+.24)*(.117+.49*fresnel)*(.32+wet_edge);
		c += vec3(.991,.493,.144)*(.089+tooth)*(.37+turbine)*collar;
		c += vec3(.431,.521,.792)*tooth*turbine;
		float rail_light = (1.-smoothstep(.012,.059,abs(off_axis-3.98)))*smoothstep(.0,.17,local.y);
		c += vec3(.671,.527,.421)*rail_light*pool*ivory;
		c += searchlight(n,r,glass) * glare * shade;
		float left = 1.-smoothstep(35.,132.,abs(world.z+1811.));
		float right = 1.-smoothstep(35.,132.,abs(world.z+2116.));
		float copper = max(.0,-n.x) * left + max(.0,n.x) * right;
		float hot = (left + right) * (.09 + .24 * max(.0,-n.y));
		c += vec3(1.,.181,.037) * (.54 * copper + hot) * glare * shade;
	}
	c *= mix(.74, 1., shade);
	c += vec3(.613,.137,.321) * pow(max(0.,-n.z),4.) * engine;
	c += vec3(1.16,.037,.021) * glass * hostile * (.114 + reflected.r * .835);
	float glow = smoothstep(1.61, 2.537, local.z) * (.119 + engine * .17) * nacelle;
	c += vec3(1.074,.146,.464) * glow;
	float strike = exp(-length(local.xz - vec2(-2.436,.811)) * 1.437);
	strike += .773 * exp(-length(local.xz - vec2(1.191,.571)) * 1.384);
	float score = clamp(strike * soot * 2.843 + soot * (.661 - plate), .0, .884);
	c = mix(c, vec3(.011,.012,.019), score);
	c += vec3(.591,.082,.011) * score * groove;
	if (leader > .5) {
		float gold = smoothstep(.239,.561,ink.g) * step(.37, ink.r);
		float light = smoothstep(.683,.857,ink.g) * step(.361,ink.b);
		float accent = pow(max(.0,dot(r,normalize(vec3(.4,.26,-.643)))), 13.);
		float belly = max(.0, -n.y);
		c += ink * vec3(.24,.114,.095) * belly;
		c *= 1. - gold * (.226 + .153 * max(.0,-n.y));
		c += gold * (vec3(.881,.471,.067) * (.273 + .275 * key + .338 * fresnel + accent));
		c += gold * reflected * vec3(.841,.482,.127) * .63;
		c += vec3(2.813,1.485,.17) * light;
		c += vec3(.421,.042,.016) * fresnel * stripe;
	}
	float target = (.214 + stripe * .721 + fresnel * .714) * pulse;
	c += vec3(2.83,1.47,.52) * target + vec3(3.02, .497, 2.17) * lamp;
	float haze = smoothstep(34., 192., length(VERTEX)) * .371;
	ALBEDO = mix(c, sky, haze);
}
