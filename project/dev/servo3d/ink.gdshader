shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float flash = 0.0;
uniform float powered = 0.0;
uniform bool scanner = false;
uniform float alarm = 0.;
varying vec3 local;

float grit(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec2 p = local.xy + local.z * vec2(.37,.73);
	float n = grit(floor(p*87.))*.65 + grit(floor(p*31.))*.35;
	float footprint = max(fwidth(p.x),fwidth(p.y));
	float wear = smoothstep(.78,.93,n)*(1.-smoothstep(.007,.023,footprint));
	n = mix(n, .5, smoothstep(.006,.026,footprint));
	float rim = smoothstep(.55,.94,1.-max(dot(NORMAL,VIEW),0.));
	vec3 enamel = mix(c, c*vec3(1.21,1.10,.77), smoothstep(.21,.56,c.r-c.b));
	ALBEDO = mix(enamel * (.92 + .16*n),vec3(.044,.023,.032),wear) * (1.-.84*rim);
	float led = step(.93,c.g);
	EMISSION = ALBEDO*vec3(.61,.48,.51)+vec3(.014,.007,.018)+c*led*2.6;
	float top = smoothstep(.27,.96,(INV_VIEW_MATRIX * vec4(NORMAL,0.)).y);
	EMISSION += top*vec3(.093,.047,.021);
	if(scanner && local.z>1.) {
		float flare = abs(local.y-.49) + 1.24*max(0.,abs(local.x)-.31);
		EMISSION += vec3(1.4,.21,.019)*(1.-smoothstep(.022,.168,flare))*(.62+alarm*.7);
	}
	EMISSION += flash*vec3(.62,.27,.078)*(.21+.85*rim)+powered*vec3(.04,.91,.85)*(.14+rim);
}

void light() {
	float strip = smoothstep(.37,.84,1.-max(0.,dot(NORMAL,VIEW)));
	DIFFUSE_LIGHT += strip*max(0.,dot(NORMAL,LIGHT))*vec3(1.86,.88,.36)*ATTENUATION;
	float key = smoothstep(-.05,.08,dot(NORMAL,LIGHT));
	float edge = smoothstep(.47,.52,dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT += ALBEDO * ATTENUATION * (key*.47+edge*.35)*vec3(1.,.89,.71);
}
