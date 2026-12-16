shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform vec3 buggy = vec3(0.);
uniform vec3 truck = vec3(0.);

varying vec3 world;
varying float fog;
varying float occlusion;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float flecks(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

float mark(float d, float halfwidth, float aa) {
	return 1. - smoothstep(halfwidth-aa, halfwidth+aa, abs(d));
}

float interval(float s, float period) {
	return (fract(s / period + .5)-.5) * period;
}

float wear(vec2 p) {
	float n = flecks(floor(p * vec2(5., 1.5))) * .42;
	n += flecks(floor(p * vec2(32.,12.))) * .37;
	n += flecks(floor(p * vec2(86.,42.))) * .21;
	return mix(n, .5, smoothstep(.03, .4, fwidth(p.y)));
}

float skid(float x, float strength, float aa) {
	float r = abs(abs(x)-.97);
	float tire = mark(r, .186, aa);
	tire -= .42 * mark(r-.077,.017,aa);
	tire -= .32 * mark(r-.139,.009,aa);
	return tire * strength;
}

void fragment() {
	vec2 p = UV;
	float x = p.x;
	float s = p.y;
	vec2 aa = clamp(fwidth(p),vec2(.004),vec2(.72));
	float dist = length(VERTEX);
	fog = smoothstep(65.,385.,dist)*.92;
	float grit = wear(p);
	float side = abs(x);
	float fleck = flecks(floor(vec2(x/3.54+.5,(s+4.)/8.)));
	vec3 tarmac = mix(vec3(.284,.282,.374), vec3(.493,.464,.523), grit+.277*fleck);
	tarmac *= .838 + .162 * smoothstep(.15,.83,grit) + .038 * sin(s * .4);
	float panel = min(abs(interval(x+1.77,3.54)),abs(interval(s+4.,8.)));
	float seam = mark(panel,.018,aa.x);
	tarmac += .057*mark(panel-.023,.019,aa.x)*(1.-smoothstep(.085,.6,aa.y));
	tarmac *= 1.-seam*.53*(1.-smoothstep(.085,.6,aa.y));
	float pins = length(vec2(abs(interval(x+1.77,3.54))-.134,interval(s,1.9)));
	tarmac *= 1.-.6*mark(pins,.032,aa.x)*(1.-smoothstep(.03,.38,aa.y));
	float arc = sin(s*.055+.2);
	float pair = skid(x + .22 + 2.45*arc, .73, aa.x);
	pair += skid(x - .18 - 2.36*sin(s*.041+.52),.45,aa.x);
	float rubber = pair * (.32+grit) * smoothstep(-.8,.24,cos(s*.054));
	tarmac = mix(tarmac,vec3(.034,.042,.087),clamp(rubber,0.,.9));
	float dash = mark(interval(s,7.),1.964,aa.y)*mark(side-2.67,.182,aa.x);
	float edge = mark(side-7.35,.087,aa.x);
	float flake = .455 + .545*smoothstep(.22,.43,grit);
	vec3 gold = vec3(1.,.51,.019);
	tarmac = mix(tarmac,gold, dash*flake);
	tarmac = mix(tarmac,vec3(.984,.983,1.),edge*flake);
	float studs = mark(interval(s,4.4),.84,aa.y)*mark(side-7.718,.181,aa.x);
	tarmac = mix(tarmac, mix(gold,vec3(.98),step(0.,x)), studs*flake*.7);
	float scuffs = mark(side-6.985,.033,aa.x)*(.32+.68*fleck);
	tarmac *= 1.-scuffs*.245;
	float checker = mod(floor(x*1.5)+floor(s*1.5), 2.);
	tarmac = mix(tarmac,vec3(.03+checker*.9),mark(s-2736.,1.333,aa.y));
	float b = length(world-buggy);
	float h = length(world-truck);
	occlusion = smoothstep(.55,2.4,b) * smoothstep(1.6,3.95,h);
	float rim = 1.-.53*smoothstep(7.21,8.17,side);
	ALBEDO = tarmac * rim * (.12+.88*occlusion);
	EMISSION = mix(ALBEDO * vec3(.282,.349,.578), vec3(.38,.615,.91), fog);
}

void light() {
	DIFFUSE_LIGHT += (1. - fog) * ATTENUATION * vec3(.773,.67,.514);
}
