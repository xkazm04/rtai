shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float flash = 0.0;
uniform float powered = 0.0;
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
	float wear = smoothstep(.754,.904,n) * (1.-smoothstep(.012,.036,fwidth(p.y)));
	float rim = smoothstep(.55,.94,1.-max(dot(NORMAL,VIEW),0.));
	ALBEDO = mix(c * (.87 + .22*n),vec3(.044,.023,.032),wear) * (1.-.84*rim);
	float led = step(.93,c.g);
	EMISSION = ALBEDO*vec3(.53,.43,.48)+vec3(.014,.007,.018)+c*led*2.6;
	EMISSION += flash*vec3(.6,.32,.11)*(.34+.75*rim)+powered*vec3(.04,.91,.85)*(.14+rim);
}

void light() {
	float strip = smoothstep(.37,.84,1.-max(0.,dot(NORMAL,VIEW)));
	DIFFUSE_LIGHT += strip*max(0.,dot(NORMAL,LIGHT))*vec3(1.38,.67,.21)*ATTENUATION;
	float key = smoothstep(-.05,.08,dot(NORMAL,LIGHT));
	float edge = smoothstep(.47,.52,dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT += ALBEDO * ATTENUATION * (key*.47+edge*.35)*vec3(1.,.89,.71);
}
