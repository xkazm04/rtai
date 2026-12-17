shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float damage = 0.;
uniform float flash = 0.0;
uniform float emissive = 2.45;
uniform float patina = 45.;
varying vec3 local;
varying float fog;

float freckles(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void vertex() {
	local = VERTEX * patina;
}

// Screen-space cutoff keeps embossed paint strokes legible on a moving belt.
vec3 chipped(vec3 tone, vec2 p) {
	float grit = freckles(floor(p));
	float stain = freckles(floor(p*.47+grit*.17));
	float gouge = freckles(floor(vec2(p.x*.219, (p.y+p.x*.173)*1.11)));
	float n = grit*.54 + stain*.46;
	float wear = smoothstep(.878,.982,n)*.72;
	wear = max(wear,smoothstep(.979,.999,gouge)*.581);
	float fade = 1.-smoothstep(.451,1.197,length(fwidth(p)));
	vec3 chip = mix(vec3(.147,.189,.241),vec3(.073,.054,.072),smoothstep(.11,.47,tone.r));
	vec3 base = mix(tone, chip, wear*fade);
	return base * mix(1.,.945+.041*stain+.05*grit,fade);
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec2 p = local.xy + local.z * vec2(.37,.73);
	float edge = 1.-max(dot(NORMAL,VIEW),0.);
	float light = step(.93,c.g);
	vec3 sky_n = (INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz;
	float up = smoothstep(-.36,.63,sky_n.y);
	float sky_rim = smoothstep(.37,.86,edge) * (.28+.72*up);
	float trim = smoothstep(.62,.67,edge)*(1.-smoothstep(.79,.94,edge));
	vec3 base = chipped(c,p) * (1.-.56*smoothstep(.86,.95,edge));
	float yellow = smoothstep(.17,.39,c.g-c.b)*(1.-smoothstep(.54,.65,c.g));
	vec3 sky = mix(vec3(.204,.243,.416),vec3(.427,.546,.683),up);
	vec3 warm = vec3(.092,.044,.003) * yellow;
	fog = smoothstep(32.,293.,length(VERTEX))*.821;
	ALBEDO = base;
	vec3 shade = base*sky+vec3(.002,.003,.008)+warm;
	shade += sky_rim*vec3(.045,.094,.19) + trim*vec3(.047,.063,.071);
	// Narrow reflected strips on the turned metal and the cabin glazing.
	vec3 reflected = reflect(-VIEW,NORMAL);
	float band = 1.-smoothstep(.026,.13,abs(reflected.x + .359*reflected.y-.543));
	shade += vec3(.034,.059,.089)*band*(.459+.541*up);
	vec3 lamp = mix(c,c*vec3(1.13,.77,.39),step(.88,c.r));
	shade += light*lamp*emissive + flash*vec3(.72,.93,1.);
	shade += vec3(.81,.057,.006)*damage*(.71*edge + .182);
	EMISSION = mix(shade, vec3(.226,.432,.806),fog);
}

void light() {
	float nl = dot(NORMAL,LIGHT);
	float fill = smoothstep(-.46,-.21,nl);
	float key = smoothstep(.013,.094,nl);
	float edge = smoothstep(.49,.57,nl);
	float shine = dot(reflect(-LIGHT,NORMAL),VIEW);
	float glint = smoothstep(.85,.96,shine);
	DIFFUSE_LIGHT += (fill*.21+key*.484+edge*.21)*vec3(1.,.945,.768)*ATTENUATION*(1.-fog);
	SPECULAR_LIGHT += vec3(.21,.171,.143)*glint*ATTENUATION*(1.-fog);
}
