shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float flash = 0.0;
uniform float powered = 0.0;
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
	float n = freckles(floor(p*101.))*.65 + freckles(floor(p*43.))*.35;
	float wear = smoothstep(.87,.916,n)*.65 * (1.-smoothstep(.012,.036,fwidth(p.y)));
	float edge = 1.-max(dot(NORMAL,VIEW),0.);
	float rim = smoothstep(.58,.65,edge) - smoothstep(.8,.96,edge);
	float light = step(.93,c.g);
	vec3 base = mix(c,vec3(.051,.04,.063),wear) * (1.-.84*smoothstep(.86,.95,edge));
	ALBEDO = base;
	EMISSION = base*vec3(.312,.39,.61)+vec3(.006,.008,.024) + rim*vec3(.096,.152,.224);
	EMISSION += light*c*3.1 + flash*vec3(1.,.75,.41)+powered*vec3(.04,.91,.85)*(.14+edge);
}

void light() {
	float nl = dot(NORMAL,LIGHT);
	float fill = smoothstep(-.4,-.33,nl);
	float key = smoothstep(.02,.07,nl);
	float edge = smoothstep(.49,.54,nl);
	float glint = smoothstep(.82,.83,dot(reflect(-LIGHT,NORMAL),VIEW));
	vec3 highlight = vec3(.53,.474,.424)*glint;
	DIFFUSE_LIGHT += (highlight+(fill*.18+key*.484+edge*.31)*vec3(1.,.96,.79))*ATTENUATION;
}
