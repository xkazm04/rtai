shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec2 worker;
uniform vec3 pad_l;
uniform vec3 pad_r;
uniform vec3 foot_l;
uniform vec3 foot_r;
uniform float charge;
uniform float sweep;
uniform float awake;
uniform float time;
varying vec2 world;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float strip(float d, float half_width) {
	float px = clamp(fwidth(d),.001,.18);
	return 1.-smoothstep(half_width-.5*px,half_width+.5*px,abs(d));
}

float downwash(vec3 fan) {
	float spread = .77 + fan.y*.17;
	float level = 1.-smoothstep(.2,3.8,fan.y);
	return level * exp(-dot(world-fan.xz,world-fan.xz)/(spread*spread));
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

void fragment() {
	vec2 p = world;
	float r = length(p);
	float a = atan(p.y,p.x);
	vec2 cell = floor(p*32.);
	vec2 local = (fract(p/2.5)-.5)*2.5;
	vec2 joint = 1.25 - abs(local);
	float d = min(joint.x,joint.y);
	float anti = smoothstep(.025,.135,length(fwidth(p)));
	float dust = mix(hash(cell),hash(floor(cell/4.)),.24);
	dust = mix(dust,.5,anti*.83);
	float scratch = hash(floor(cell*vec2(.17,1.)));
	float wear = hash(floor(cell*.23));
	float age = hash(floor(p/2.5));
	vec3 dark = vec3(.008,.015,.013);
	vec3 c = mix(vec3(.048,.074,.067),vec3(.096,.153,.127),age);
	c *= (.48+.69*dust+.352*scratch);
	c = mix(c,vec3(.161,.069,.032),step(.68,.53*dust+.35*wear+.12*scratch)*.63);
	c *= 1.-.44*strip(d,.117);
	c = mix(c,dark,strip(d,.024)*.85);
	c += vec3(.081,.076,.056)*strip(max(local.x,local.y)-1.2,.009);
	c = mix(c,dark,strip(length(joint-.127),.042));
	float ring = strip(r-11.94,.067);
	// Dim the inner calibration ring as the scanner acquires the player.
	float center = strip(r-4.1,.073)*mix(.84,.24,smoothstep(2.87,3.54,time));
	float crossline = strip(min(abs(p.x),abs(p.y)),.056);
	crossline *= step(4.1,r)*step(r,11.94)*step(.08,fract(r*.89));
	float ticks = step(.88,fract(a*24./3.14159265)) * strip(r-12.26,.162);
	float caution = mix(.13,.96,step(.43,fract(a*49./3.14159265 + r*.98)));
	float band = strip(r-13.07,.36);
	c = mix(c,vec3(.45,.235,.026)*caution,band*(.71+dust*.28));
	float idle = mix(.8,.19,smoothstep(2.87,3.54,time));
	float paint = max(ring, max(center,max(crossline*idle,ticks*.53)));
	paint *= mix(.39,1.,smoothstep(.0,.32,awake));
	float grate = strip(r-20.67,.43);
	float slats = step(.44,fract(a*190./3.14159265));
	c = mix(c,mix(vec3(.064,.061,.043),dark,slats),grate);
	c = mix(c,dark,smoothstep(21.3,21.46,r));
	paint *= smoothstep(.09,.4,wear*.52+dust*.48);
	vec3 sodium = vec3(1.32,.293,.026);
	c = mix(c,sodium*.56,paint);
	float pool = exp(-1.6*length((p-worker)*vec2(.77,1.)));
	vec3 spill = vec3(.014,.617,.243)*(.147+charge)*pool*(.09+dust*.99);
	float lamps = step(.55,fract(a*8./3.14159265)) * exp(-.59*abs(r-19.));
	spill += vec3(.161,.029,.005) * lamps * dust;
	spill += sodium*(.097+sweep*.14)*(exp(-9.*abs(r-11.94))+exp(-9.*abs(r-4.1)));
	float led = strip(r-12.77,.066)*step(.32,fract(a*24./3.14159265));
	float beam = pow(max(0.,cos(a*3.+time*2.33)),7.);
	spill += sodium*(.37+beam)*led*sweep;
	spill += vec3(.19,.035,.005)*(downwash(pad_l)+downwash(pad_r))*dust;
	float feet = min(distance(p,foot_l.xz),distance(p,foot_r.xz));
	c *= .27+.73*smoothstep(.33,1.3,feet);
	c *= .47+.53*smoothstep(.29,.92,distance(p,worker));
	ALBEDO = c;
	if (r>21.6) discard;
	EMISSION = c*vec3(.051,.073,.06) + paint*sodium*.44 + spill;
}

void light() {
	DIFFUSE_LIGHT += ATTENUATION*vec3(.76,.64,.65);
}
