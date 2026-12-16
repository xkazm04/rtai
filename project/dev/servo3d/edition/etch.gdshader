shader_type spatial;
render_mode unshaded;

uniform float flash = 0.;
uniform float powered = 0.;
uniform float overdrive = 0.;
uniform bool worker = false;
instance uniform bool rotor = false;
varying vec3 local;
varying vec3 normal_world;

// Opaque press inks. The kit's vertex paint selects a ramp, including a separate dark metal ramp.
const vec3 INK = vec3(.0075, .00802, .02624);
const vec3 PAGE = vec3(1., .89627, .67244);
const vec3 GOLD = vec3(1., .51492, .02732);
const vec3 SCARLET = vec3(.87962, .0382, .04971);
const vec3 MINT = vec3(.03071, .88792, .6376);

void vertex() {
	local = VERTEX;
	normal_world = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float tint(vec2 at, float radius) {
	vec2 cell = fract(mat2(vec2(.8, .6), vec2(-.6,.8)) * at / 5.) - .5;
	return 1. - smoothstep(radius - .085, radius + .085, length(cell));
}

float gouge(float k) {
	return smoothstep(.21, .5, sin(k)) * (1.-smoothstep(.88, 3.04, fwidth(k)));
}

vec3 alloy(vec3 c, float light, float dot_ink) {
	float steel = smoothstep(.017, .22, c.r);
	vec3 shade = mix(vec3(.007, .007, .02217), vec3(.05613, .05127, .14413), steel);
	vec3 face = mix(vec3(.02217, .02122, .05127), vec3(.25818, .30499, .49102), steel);
	vec3 shine = mix(vec3(.06125, .05448, .12744), vec3(.72306, .75294, .67244), steel);
	if (c.r > .9 && c.b < .09 && c.g > .21) {
		shade = mix(vec3(.49102, .04667, .02122), vec3(.18116, .01681, .06663), overdrive);
		face = mix(GOLD, vec3(1., .14126, .02956), overdrive);
		shine = mix(vec3(1., .7454, .18447), vec3(1., .51492, .03434), overdrive);
	} else if (c.r > .9 && c.b < .09) {
		shade = vec3(.28315, .0137, .0648);
		face = SCARLET;
		shine = vec3(1., .1912, .09531);
	} else if (c.r > .91) {
		shade = vec3(.38643, .36131, .521);
		face = vec3(1., .87962, .68669);
		shine = vec3(1., 1., .9131);
	} else if (c.r > .59 && c.b > .25) {
		shade = vec3(.12744, .08022, .15896);
		face = vec3(.6376, .34191, .1912);
		shine = vec3(1., .75294, .40724);
	} else if (c.r > .28 && c.b < .18) {
		shade = vec3(.14413, .02416, .0648);
		face = vec3(.65141, .09531, .0356);
		shine = vec3(.98225, .38133, .07036);
	}
	float bevel = smoothstep(.51,.57,light);
	shade = mix(shade, face, (1.-smoothstep(-.77,-.46,light))*.31);
	vec3 paint = mix(shade, face, smoothstep(-.25, -.18, light));
	paint = mix(paint, shine, bevel);
	float mid = (1.-smoothstep(.035,.41,light)) * smoothstep(-.68,-.1,light);
	return mix(paint, INK, dot_ink * (.105 + .38 * mid) * (1.-bevel));
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 n = normalize(normal_world);
	float light = dot(n, normalize(vec3(-.72,.87,.318)));
	float facing = max(0., dot(NORMAL, VIEW));
	float contour = 1. - smoothstep(.12, .36, facing);
	float gloss = dot(normalize(vec3(.64,.74,-.31)), n);
	vec3 paint = alloy(c, light, tint(FRAGCOORD.xy, .263));
	// A curved reflection rides across the cylinders. Reserve solid ink for the joint recesses.
	float reflection = smoothstep(.66, .72, gloss) * (1. - smoothstep(.79,.81,gloss));
	paint = mix(paint, PAGE, reflection * (.15 + .43*smoothstep(.03,.46,c.r)));
	if (rotor) {
		float r = length(local.xz);
		float a = atan(local.x, local.z);
		float spokes = smoothstep(.58, .92, cos(3.*a+2.7*r));
		float groove = gouge(r*108.);
		vec3 fan = mix(INK, vec3(.19807, .22697, .33716), spokes) * (.58+.42*groove);
		float disc = (1.-smoothstep(.89,.99,r))*smoothstep(.29,.38,r)*step(.097,local.y);
		paint = mix(paint, fan, disc);
	}
	float knife = gouge(dot(local, vec3(106.,53.,-33.))+.57*sin(local.x*7.));
	float edge = smoothstep(.18,.37,facing) * (1.-smoothstep(.37,.54,facing));
	paint = mix(paint, INK, knife * .49 * edge);
	paint = mix(paint, INK, contour*.93);
	float rim = smoothstep(.33,.51,gloss) * (1. - smoothstep(.28,.44,facing));
	paint = mix(paint, worker ? PAGE : GOLD, .76 * rim);
	if (c.g > .91) {
		paint = c.b>.45 ? MINT : vec3(1., .96469, .55834);
	}
	paint = mix(paint, MINT, powered * (.15 + .58*edge + .17*smoothstep(.025,.56,c.r)));
	float glint = .036 + .48 * smoothstep(.01,.39,c.r) + .29 * rim;
	ALBEDO = mix(paint, mix(vec3(1., .21953, .0865), PAGE, smoothstep(.027,.32,c.r)), flash * glint);
}
