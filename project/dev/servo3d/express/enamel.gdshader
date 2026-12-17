shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float flash = 0.0;
uniform float powered = 0.0;
uniform vec4 pulse = vec4(0.);
uniform vec3 tint = vec3(0.);
varying vec3 local;

float freckles(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec2 p = local.xy + local.z * vec2(.37,.73);
	float n = freckles(floor(p*83.))*.65 + freckles(floor(p*37.))*.35;
	float wear = smoothstep(.87,.916,n)*.32 * (1.-smoothstep(.005,.023,length(fwidth(p))));
	float edge = 1.-max(dot(NORMAL,VIEW),0.);
	float light = step(.93,c.g);
	vec3 sky_n = (INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz;
	float up = smoothstep(-.36,.63,sky_n.y);
	float sky_rim = smoothstep(.37,.86,edge) * (.28+.72*up);
	float trim = smoothstep(.52,.63,edge)*(1.-smoothstep(.79,.94,edge));
	vec3 base = mix(c,vec3(.051,.04,.063),wear) * (1.-.78*smoothstep(.86,.95,edge));
	float yellow = smoothstep(.17,.39,c.g-c.b)*(1.-smoothstep(.54,.65,c.g));
	vec3 sky = mix(vec3(.242,.263,.408),vec3(.42,.526,.65),up);
	vec3 warm = vec3(.092,.044,.003) * yellow;
	ALBEDO = base;
	EMISSION = base*sky+vec3(.002,.003,.008)+warm;
	EMISSION += sky_rim*vec3(.06,.142,.25) + trim*vec3(.047,.063,.071);
	vec3 lamp = mix(c,c*vec3(1.13,.77,.39),step(.88,c.r));
	EMISSION += light*lamp*4.9 + flash*vec3(.74,.492,.244)+powered*vec3(.018,.85,.77)*(.068+edge);
	if (pulse.w > 0.) {
		vec3 delta = (VIEW_MATRIX * vec4(pulse.xyz, 1.)).xyz - VERTEX;
		float dist = max(.001, length(delta));
		float bounce = 1. - smoothstep(.16, 2.26, dist);
		float facing = smoothstep(-.28, .63, dot(NORMAL, delta / dist));
		float reflection = smoothstep(.7, .96, dot(reflect(-delta / dist, NORMAL), VIEW));
		float glint = (.031 + .59 * facing + .36 * edge + .81 * reflection) * bounce * pulse.w;
		EMISSION += tint * glint;
	}
}

void light() {
	float nl = dot(NORMAL,LIGHT);
	float fill = smoothstep(-.46,-.21,nl);
	float key = smoothstep(.013,.094,nl);
	float edge = smoothstep(.49,.57,nl);
	float shine = dot(reflect(-LIGHT,NORMAL),VIEW);
	float glint = smoothstep(.82,.93,shine);
	DIFFUSE_LIGHT += (fill*.21+key*.484+edge*.21)*vec3(1.,.945,.768)*ATTENUATION;
	SPECULAR_LIGHT += vec3(.21,.171,.143)*glint*ATTENUATION;
}
