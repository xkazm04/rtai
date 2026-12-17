shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 buggy = vec3(0.);
uniform vec3 pink_car = vec3(0.);
uniform vec3 cyan_car = vec3(0.);
uniform sampler2D stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float horn = 120.;
uniform vec4 line = vec4(0.,0.,0.,1.);

varying vec3 world;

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

float skid(float x, float strength, float aa) {
	float r = abs(abs(x)-.97);
	float tire = mark(r, .186, aa);
	tire -= .42 * mark(r-.077,.017,aa);
	tire -= .32 * mark(r-.139,.009,aa);
	return tire * strength;
}

vec3 under(vec3 origin, vec3 tint, float grit) {
	vec3 delta = world - origin;
	float r = length(delta);
	float d = smoothstep(.91,2.52,r);
	return tint*(1.-smoothstep(.42,3.54,r))*(.2+.65*d)*grit;
}

void fragment() {
	vec2 p = UV;
	float x = p.x;
	float s = p.y;
	vec2 aa = clamp(fwidth(p),vec2(.004),vec2(.72));
	float dist = length(VERTEX);
	float fog = smoothstep(45.,156.,dist)*.92;
	float grit = flecks(floor(p*vec2(54.,31.)))*.21+flecks(floor(p*vec2(18.,13.)))*.37;
	float scratches = flecks(floor(p*vec2(52.,3.12)));
	vec3 chip = texture(stone,p*vec2(.249,.172)).rgb;
	grit += scratches*.42;
	grit = mix(grit,.19+chip.g*.94,.534);
	float speck = 1.-smoothstep(.03,.46,aa.y);
	grit = mix(.46,grit,speck);
	float side = abs(x);
	float fleck = flecks(floor(vec2(x/3.54+.5,(s+4.)/8.)));
	vec3 road = mix(vec3(.006,.004,.014),vec3(.088,.054,.083),grit*grit+.18*fleck);
	float seam = min(abs(interval(x+1.77,3.54)),abs(interval(s+4.,8.)));
	road *= 1.-mark(seam,.021,aa.x)*.71*speck;
	float arc = sin(s*.055+.2);
	float pair = skid(x + .22 + 2.45*arc, .73, aa.x);
	pair += skid(x - .18 - 2.36*sin(s*.041+.52),.45,aa.x);
	float rubber = pair * (.32+grit) * smoothstep(-.8,.24,cos(s*.054));
	float offset = .38*(grit-.5);
	float wave = sin(4.09*x+offset+sin(.126*s)+.47*sin(s*.74));
	float wet = smoothstep(.22,.815,grit)*(.21+.79*smoothstep(-.7,.26,wave));
	float lane = smoothstep(-.75,.54,sin(x*1.14+.66*sin(s*.36)));
	vec3 pink = vec3(1.,.017,.278);
	vec3 gold = vec3(1.,.255,.031);
	vec3 green = vec3(.401,1.,.016);
	vec3 reflected = mix(pink,gold,lane);
	reflected = mix(reflected, green, .49*smoothstep(.57,.98,sin(x*1.83+s*.31)));
	float pools = smoothstep(.16,.89,sin(.261*s)+.48*cos(s*.61));
	road += reflected*wet*(.061+.33*pools+.68*smoothstep(3.,7.87,side));
	road = mix(road,vec3(.009,.004,.016),clamp(rubber,0.,.85));
	float dash = mark(interval(s,7.),1.79,aa.y)*mark(side-2.67,.097,aa.x);
	road = mix(road,vec3(.57,.415,.265),dash*grit);
	road += mark(side-7.11,.115,aa.x)*pink*(.76+wet*2.);
	float trim = mark(side-7.54,.176,aa.x)*mark(interval(s,1.34),.477,aa.y);
	road += mix(pink,gold,step(x,0.))*trim*(.062+grit);
	float tracking = mix(line.y,line.w,smoothstep(line.x,line.z,s));
	float dx = abs(x - tracking);
	float ahead = s - line.x;
	float cue = mark(interval(s+.82*dx,4.35),.614,aa.y)*mark(dx,1.145,aa.x);
	cue *= smoothstep(1.9,6.6,ahead)*(1.-smoothstep(27.,49.,ahead));
	cue *= 1.-smoothstep(line.z-1.,line.z+1.,s);
	float racing = 1.-smoothstep(2721.,2735.,s);
	road += green*cue*racing*(.48+grit*1.23);
	road += green*wet*racing*mark(dx,1.39,aa.x)*smoothstep(3.,12.,ahead)*.23;
	if(horn < 33. && ahead > .0){
		float d = length(vec2(x-line.y,ahead*.87)) - .83*horn;
		float wavefront = mark(d,.267,aa.y)+.5*mark(d+2.34,.182,aa.y);
		float echo = smoothstep(.47,3.,ahead)*(1.-smoothstep(8.,33.,horn));
		road += wavefront*echo*vec3(.029,1.574,1.39);
	}
	float checker = mod(floor(x*1.5)+floor(s*1.5), 2.);
	road = mix(road,vec3(.03+checker*.9),mark(s-2736.,1.333,aa.y));
	float shade = smoothstep(.89,2.45,length(world-buggy));
	shade *= smoothstep(.93,2.44,length(world-pink_car))*smoothstep(.93,2.44,length(world-cyan_car));
	road += under(buggy,vec3(1.,.053,.012),grit)+under(pink_car,pink,grit)+under(cyan_car,vec3(.027,.55,.92),grit);
	ALBEDO = mix(road*(.065+.935*shade),vec3(.179,.042,.113),fog);
}
