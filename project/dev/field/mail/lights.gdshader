shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
#include "road.gdshaderinc"
#include "distance.gdshaderinc"
uniform bool verge = false;
uniform bool span = false;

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

// The crossing has floodlights over the steelwork and separate pools
// from the railway lamps. Use the same dimensions as the two trusses.
vec3 span_light(vec3 c, vec3 tint, vec3 n, float wet, float dist) {
	float x = abs(world.x);
	float axial = abs(world.z + 1117.);
	if (world.z < -4000.) axial = abs(world.z + 7257.);
	float pier = abs(axial - 234.);
	float near_pier = 1. - smoothstep(4.,14.,pier);
	float column = 1. - smoothstep(3.,9.,abs(x-49.));
	float edge = near_pier * column;
	float y = world.y;
	float chord = min(abs(y - 55.),min(abs(y - 76.),abs(y - 93.)));
	float rail = 1. - smoothstep(.7,8.,chord);
	float level = fract((y + 6.) / 13.77);
	float wave = (1. - smoothstep(.0,.79,level)) * .96 + smoothstep(.72,1.,level) * .33;
	float pale = max(.0,dot(n,vec3(-.26,.69,.65)));
	float open = 1. - smoothstep(146.,372.,dist);
	vec3 gold = vec3(.983,.291,.071);
	vec3 spill = gold * (.086 + .91 * wet);
	c += tint * vec3(.423,.49,.731) * (.13 + .63 * pale) * (.43 + wet);
	c += (tint + .073) * spill * (.93 + .81 * open) * max(edge * wave, near_pier * rail);
	float line = 1. - smoothstep(.22,2.1,abs(x - 30.1));
	float light = .5 + .5 * cos((world.z + 1117. + step(-4000.,world.z)*4.) * .1277);
	float field = smoothstep(4.,48.,x) * (1.-smoothstep(-22.,-15.,y));
	float patch = field * pow(light,4.) * wet * (.371 + .77 * open);
	c += mix(vec3(.133,.216,.329),gold,line) * patch * (.116 + .591 * pale);
	float warning = smoothstep(38.,43.,x) * field;
	float arc = exp(-abs(cos((world.z + 1117.) * .13425)) * 4.);
	c += warning * gold * (.063 + .47 * arc) * (.23 + 1.13 * wet);
	// Specular pickup from the cable lighting along the flanks, with
	// flooded ballast on either side of the metro running rails.
	float wet_track = smoothstep(.5,.91,n.y) * (1.-smoothstep(-21.,-18.,y));
	float rail_pair = abs(abs(x-30.1)-1.16);
	float rail_light = exp(-3.1*rail_pair);
	float sleepers = .5 + .5*cos(world.z * 6.28318/1.49);
	float texture_fade = 1.-smoothstep(52.,124.,dist);
	float wet_edge = 1.-smoothstep(3.,7.,abs(x-30.1));
	c *= 1. - .431*wet_track*wet_edge*sleepers*texture_fade;
	c += wet_track * wet_edge * (.14 + .79*wet) * (.19 + .56*light) *
		(vec3(.079,.096,.136) + vec3(.52,.411,.356)*rail_light);
	float trim = smoothstep(13.45,14.6,x)*(1.-smoothstep(24.,26.,x));
	float joint = abs(fract((world.z+1117.) / 12.)-.5);
	float shine = 1.-smoothstep(.0,.049,joint);
	c += trim*wet_track*vec3(.137,.157,.21)*(.33 + wet * (.67+shine));
	// Service stripes flank the deck, below the traffic and the sleepers.
	float shoulder = trim * wet_track;
	float seam = exp(-12.*abs(x-16.63)) + exp(-12.*abs(x-23.74));
	float hatch = fract((world.z + x*.64) / 2.778);
	float zone = smoothstep(20.1,20.43,x)*(1.-smoothstep(23.37,23.68,x));
	float slash = 1.-smoothstep(.114,.23,abs(hatch-.5));
	float lane = wet * (.401+.52*light);
	c *= 1.-.58*shoulder;
	c += shoulder * (.38 + lane) * (.427 + texture_fade * .627) *
		(vec3(.683,.591,.534)*seam + vec3(.353,.149,.046)*slash*zone);
	float wet_streaks = abs(fract((x + wet*.088)*1.51)-.5);
	c += shoulder * vec3(.159,.113,.167) * wet_streaks * lane;
	return c;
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
	if (span) c = span_light(c,tint,n,wet,dist);
	if (world.y < -20. && world.z < -1572. && world.z > -2396.) {
		float slide = mod(clock * 8.92, 20.) - 10.;
		float z = abs(mod(world.z + 1584. + slide * sign(world.x), 20.) - 10.);
		float x = abs(abs(world.x)-25.6);
		float warm = 1.-smoothstep(1.,8.,x);
		warm *= 1.-smoothstep(1.71,11.,z);
		warm *= smoothstep(-39.,-29.,world.y);
		c += vec3(.953,.136,.013)*warm*warm*(.34+.85*wet);
	}
	if (world.z < -1734. && world.z > -2193.) {
		vec3 left = vec3(-74.,-4.,-1806.);
		vec3 right = vec3(75.,-4.,-2110.);
		float heat = min(length(world-left),length(world-right));
		float lava = 1.-smoothstep(3.,39.,heat);
		c += vec3(.657,.09,.014)*lava*lava*(.43+.837*wet)*pulse;
	}
	c = mix(c, tint * (glint * 2.29 * pulse), neon);
	vec3 final_ink = veiling(c, veil, dist, world.y);
	vec3 ray = normalize(world - CAMERA_POSITION_WORLD);
	ALBEDO = vanish(final_ink, ray, dist, -CAMERA_POSITION_WORLD.z, clock);
}
