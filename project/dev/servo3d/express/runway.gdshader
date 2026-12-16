shader_type spatial;

uniform float pulse = 0.0;
uniform vec3 boot_l = vec3(0.,2.,0.);
uniform vec3 boot_r = vec3(0.,2.,0.);
uniform vec3 claw_l = vec3(0.,2.,0.);
uniform vec3 claw_r = vec3(0.,2.,0.);
varying vec2 world;

float contact(vec2 p, vec3 sol, float radius) {
	vec2 dist = (p-sol.xz) / radius;
	return exp2(-dot(dist,dist)) * (1.-smoothstep(.005, radius, sol.y));
}

float hash(vec2 p) {
	vec3 v=fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float noise_at(vec2 p) {
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	vec2 i=floor(p);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}

// Keep the line threshold stable a long way down the strip.
float line(float dist, float width) {
	float px = max(.002,fwidth(dist));
	return 1.-smoothstep(max(0.,width-px*.5),width+px*.5,abs(dist));
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

void fragment() {
	vec2 p = world;
	float radius = length(p);
	float angle = atan(p.y,p.x) / TAU;
	float coarse = noise_at(p*.7)*.54 + noise_at(p*vec2(2.2,4.))*.46;
	float fine = noise_at(p*11.)*.51 + noise_at(p*vec2(25.,9.))*.49;
	fine = mix(fine,.5,smoothstep(.04,.18,length(fwidth(p))));
	vec2 tile = abs(mod(p,2.4)-1.2);
	float joint = 1.2 - max(tile.x,tile.y);
	float nearby = 1.-smoothstep(.025,.206,length(fwidth(p)));
	float sunbleach = hash(floor(p/2.4));
	vec3 stone = mix(vec3(.514,.51,.607),vec3(.944,.863,.788),coarse);
	stone *= .78 + sunbleach*.148 + fine*.14;
	vec3 ink = vec3(.039,.065,.132);
	vec3 gold = vec3(1.,.56,.017);
	vec3 white = vec3(.996,.97,.935);

	float dashed = step(.41,fract(angle*72.));
	float center = line(radius-3.04,.059) * step(.24,fract(angle*24.));
	float border = max(line(radius-12.,.17),line(radius-11.74,.026));
	float zone = line(radius-12.31,.1)*dashed;
	float lane = line(abs(p.x)-4.5,.064)*step(6.6,abs(p.y));
	float stopbar = line(abs(p.y)-7.19,.84)*line(p.x,5.25)*step(.47,fract((p.x+.14)*1.24));
	float chevron = line(abs(p.y)+abs(p.x)*.61-5.3,.14)*line(p.x,1.21);
	float taxiline = line(abs(p.x)-16.,.11)+line(abs(p.y)-18.,.16);
	float markings = max(border,max(lane,max(stopbar,chevron)));
	float wear = smoothstep(.19,.42,fine*.6 + coarse*.4);
	vec3 c = mix(stone,gold,wear*max(markings,min(1.,taxiline)));
	c = mix(c,white,wear*max(zone,center));
	c = mix(c,ink,line(joint,.009)*.68*nearby);
	c += vec3(.115,.101,.091)*line(joint-.024,.01)*nearby;
	c = mix(c,ink,line(length(tile-vec2(1.08)),.019)*.63*nearby);
	float bulb = line(radius-12.02,.042) * step(.77,fract(angle*48.));
	c = mix(c,ink,line(radius-12.,.082));
	c *= .93 + fine*.105;
	c = mix(vec3(.366,.387,.52),c,.54+.46*nearby);
	float shadow = max(contact(p,boot_l,.392),contact(p,boot_r,.392));
	shadow = max(shadow,max(contact(p,claw_l,.726),contact(p,claw_r,.726)));
	c *= 1. - .82 * shadow;
	ROUGHNESS = .178 + .24*fine;
	SPECULAR = .56;
	float sheen = pow(1.-dot(NORMAL,VIEW),5.);
	float haze = smoothstep(25.,156.,radius);
	ALBEDO = c;
	EMISSION = c * vec3(.017,.046,.183);
	EMISSION += sheen * vec3(.04,.046,.09) + haze * vec3(.023,.036,.078);
	EMISSION += vec3(1.,.7,.34)*bulb*(1.9+.9*cos(angle*8.*TAU-pulse*2.7));
}

void light() {
	DIFFUSE_LIGHT += vec3(.917,.822,.786)*ATTENUATION;
}
