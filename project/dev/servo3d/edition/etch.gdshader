shader_type spatial;
render_mode unshaded;
uniform float flash = 0.;
uniform float powered = 0.;
uniform float overdrive = 0.;
uniform bool worker = false;
instance uniform bool visor = false;
instance uniform bool rotor = false;
varying vec3 local;
varying vec3 normal_world;

const vec3 INK = vec3(.01521, .01033, .00802);
const vec3 PAGE = vec3(1., .7913, .521);
const vec3 GOLD = vec3(1., .45079, .02519);
const vec3 MINT = vec3(.11193, .98225, .76052);

void vertex() {
	local = VERTEX;
	normal_world = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

// Fade the finer cuts to their average tone as the surface turns away.
float gouge(float k) {
	return mix(smoothstep(.12, .62, sin(k)), .38, smoothstep(.91,3.2,fwidth(k)));
}

// A broken drypoint flick. Map it on the plate and fade it before the cut becomes subpixel.
float fleck(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float scratches(vec2 point) {
	vec2 uv = vec2(point.x+.28*point.y,point.y-.11*point.x)*vec2(16.8,8.2);
	vec2 footprint = fwidth(uv);
	float fade = 1.-smoothstep(.15,.43,max(footprint.x,footprint.y));
	float key = fleck(floor(uv));
	vec2 p = fract(uv)-.5;
	float edge = abs(p.x + p.y*(.58-key)*.84) + .43*abs(p.y);
	float nick = .137+.031*cos(p.y*21.+key*7.);
	return (1.-smoothstep(.049,nick,edge))*fade*smoothstep(.57,.74,key);
}

vec3 alloy(vec3 c, float light, float cut) {
	float steel = smoothstep(.02, .19, c.r);
	vec3 shade = mix(vec3(.00972, .0075, .00651), vec3(.02956, .0185, .01229), steel);
	vec3 face = mix(vec3(.01521, .01161, .00913), vec3(.21953, .12477, .07036), steel);
	vec3 shine = mix(vec3(.05781, .03434, .02029), vec3(.68669, .48515, .28315), steel);
	if (c.r > .9 && c.b < .09 && c.g > .21) {
		shade = mix(vec3(.22697, .05448, .00518), vec3(.37124, .01764, .00402), overdrive);
		face = mix(GOLD, vec3(1., .13843, .00561), overdrive);
		shine = mix(vec3(1., .5972, .0865), vec3(1., .41254, .02519), overdrive);
	} else if (c.r > .9 && c.b < .09) {
		shade = vec3(.32778, .0319, .00335);
		face = vec3(1., .11954, .00402);
		shine = vec3(1., .22697, .016);
	} else if (c.r > .91) {
		shade = vec3(.31855, .17144, .08228);
		face = vec3(.93869, .69387, .40198);
		shine = vec3(1., .84687, .60383);
	} else if (c.r > .28) {
		shade = vec3(.07036, .0382, .02315);
		face = c.g < .32 ? vec3(.6105, .33716, .13287) : vec3(.48515, .33245, .19807);
		shine = vec3(.89627, .61721, .36131);
	}
	float bevel = smoothstep(.57,.62,light);
	vec3 paint = mix(shade, face, smoothstep(-.05,.03,light));
	paint = mix(paint, shine, bevel);
	float mid = 1.-smoothstep(-.06,.36,light);
	return mix(paint, INK, cut * (.18 + .78 * mid) * (1.-.73*bevel));
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 n = normalize(normal_world);
	float light = dot(n, normalize(vec3(-.69,.88,.435)));
	float bounce = dot(n,normalize(vec3(.81,.17,-.58)));
	light += (worker ? .49 : .24)*smoothstep(.58,.93,bounce);
	float facing = max(0., dot(NORMAL, VIEW));
	float contour = 1. - smoothstep(.094,.25, facing);
	float gloss = dot(normalize(vec3(.64,.74,-.31)), n);
	vec3 cell = local;
	if (rotor) cell = vec3(length(local.xz), local.y, 0.);
	float cut = gouge(dot(cell, vec3(231., 114.,-164.)) + 1.1*sin(cell.y*8.));
	float edge = smoothstep(.19,.28,facing) * (1.-smoothstep(.33,.56,facing));
	vec3 paint = alloy(c,light,cut);
	// A strip of reflected paper and the light cut at the shadow terminator.
	float strip = smoothstep(.67,.69,gloss) * (1. - smoothstep(.78,.802,gloss));
	float kick = 1.-smoothstep(-.78,-.72,light);
	paint = mix(paint, PAGE, strip * (.02+.37*smoothstep(.015,.39,c.r)));
	paint = mix(paint, PAGE, kick * (.05+.36*cut) * smoothstep(.016,.09,c.r));
	vec2 plate = cell.xy + cell.zz*vec2(.73,.81);
	float nick = scratches(plate);
	float blade = gouge(dot(cell, vec3(-37.,211.,62.)) + 2.12*sin(plate.x*12.));
	float wear = sin(dot(cell,vec3(19.,9.,-21.))) + .59*cos(17.*plate.y);
	float score = smoothstep(.94,1.43,wear);
	float coat = smoothstep(.20,.35,c.r);
	paint = mix(paint,INK,cut*.72*edge);
	paint = mix(paint,INK,.89*coat*max(nick,blade*score*.9));
	vec3 steel = c.r>.9 && c.b<.09 ? vec3(1., .77582, .32778) : PAGE;
	float grazed = smoothstep(-.17,.23,light);
	float dry = scratches(-plate.yx*.776);
	paint = mix(paint,steel,(.23+.72*grazed)*max(dry, .61*score*cut*edge));
	paint = mix(paint, INK, contour*.93);
	float rim = smoothstep(.14,.41,gloss) * (1. - smoothstep(.16,.3,facing));
	paint = mix(paint, PAGE, .78 * rim);
	if (c.g > .91) paint = c.b>.45 ? MINT : vec3(1., .89627, .41789);
	if (visor && local.z>.99) {
		float lens = abs(local.y-.49) + .47*max(0.,abs(local.x)-.38);
		vec3 amber = mix(vec3(1., .12744, .00368), vec3(1., .84687, .30947), 1.-smoothstep(.01,.057,lens));
		paint = mix(paint,amber,.93*(1.-smoothstep(.031,.115,lens)));
	}
	if (rotor && length(local.xz)<.27) paint = mix(INK,paint,.023);
	paint = mix(paint, MINT, powered * (.15 + .58*edge + .17*smoothstep(.025,.56,c.r)));
	float glint = .024 + .48 * smoothstep(.01,.39,c.r) + .29 * rim;
	ALBEDO = mix(paint, mix(vec3(1., .19462, .01681), PAGE, smoothstep(.027,.32,c.r)), flash * glint);
}
