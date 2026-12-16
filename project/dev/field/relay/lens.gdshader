shader_type spatial;
render_mode unshaded;
uniform float charge = .8;
uniform float damage = 0.;
uniform float rush = 0.;
uniform float bank = 0.;
varying vec3 dome;

void vertex() {
	dome = VERTEX/.057;
}

void fragment() {
	vec2 p = dome.xy;
	vec3 n = normalize(NORMAL);
	float edge = 1.-max(0.,dot(n,VIEW));
	float r = length(p);
	float ring = 1.-smoothstep(.013,.029,abs(r-.319));
	float pin = 1.-smoothstep(.045,.069,r);
	vec3 teal = mix(vec3(.005,.717,.84),vec3(1.5,.57,.009),bank);
	teal = mix(teal, vec3(1.47,.062,.015), damage);
	vec3 c = mix(vec3(.006,.013,.055),vec3(.007,.109,.183),smoothstep(.11,.96,p.y+.5));
	vec2 shine = p + vec2(.37,-.63);
	vec2 tab = p+vec2(-.391,-.672);
	c += vec3(.181,.35,.609)*(1.-smoothstep(.169,.861,length(shine)));
	c += vec3(.713,.81,.97)*(1.-smoothstep(.132,.156,length(shine*vec2(.73,1.1))));
	c += vec3(.48,.53,.578)*(1.-smoothstep(.141,.159,length(tab*vec2(.5,1.38))));
	c += teal*.26*(1.-smoothstep(.064,.611,r));
	c += teal * (ring+pin)*3.*charge;
	c += vec3(.19,.317,.451)*edge + vec3(.177,.272,.551)*smoothstep(.83,.966,r);
	// A segmented charge readout underneath the glass.
	float angle = atan(p.x,p.y)/TAU+.5;
	float sector = smoothstep(.1,.14,fract(angle*10.));
	float dial = (1.-smoothstep(.053,.081,abs(r-.699)))*sector;
	c += dial*mix(vec3(.048,.12,.143),teal*.763,1.-step(charge,angle));
	float radiator = 1.-smoothstep(.017,.041,abs(r-.488));
	c += teal*radiator*bank*1.72;
	ALBEDO = c + mix(vec3(.07,.88,.79),teal,bank)*rush;
}
