shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying float fog;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

float flecks(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

void fragment() {
	vec2 p = vec2(local.x+local.z,local.y);
	float age = flecks(floor(p*vec2(4.,14.)))*.48 + flecks(floor(p*16.))*.52;
	float wear = smoothstep(.85,.89,age) * (1.-smoothstep(.043,.13,length(fwidth(p))));
	float fade = .92 + .08 * sin(local.y*.39) + age * .097;
	float base_ao = smoothstep(-.2,.9,local.y);
	vec3 base = mix(COLOR.rgb,vec3(.18,.085,.028),wear*.65)*fade*(.41+base_ao*.59);
	fog = smoothstep(29.,151.,length(VERTEX))*.68;
	vec3 rim = vec3(.05,.07,.092)*step(.75,1.-dot(NORMAL,VIEW));
	vec3 shade = (base * vec3(.34,.376,.56) + vec3(.012,.025,.054)) + rim;
	float gold = smoothstep(.26,.64,base.r-base.b);
	shade += vec3(.186,.114,.008)*gold;
	ALBEDO = base;
	EMISSION = mix(shade, vec3(.21,.418,.79),fog);
}

void light() {
	float sun = smoothstep(-.07,.05,dot(NORMAL,LIGHT));
	float sky = smoothstep(.44,.55,dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT += ATTENUATION*(sun*.51+sky*.27)*vec3(1.,.96,.87)*(1.-fog);
}
