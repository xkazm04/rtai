shader_type spatial;
render_mode specular_disabled;
uniform vec3 tag;
uniform vec3 halo;
uniform vec3 torque;
uniform bool evening = false;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

float hash(vec2 p) {
	vec3 v=fract(vec3(p.xyx)*.1031);
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float grain(vec2 p) {
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	vec2 i=floor(p);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),
	           mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}

float stroke(float v, float w) {
	float px=max(fwidth(v),.002);
	return 1.-smoothstep(w-.48*px,w+.48*px,abs(v));
}

float contact(vec2 p,vec3 foot,float r){
	vec2 q=(p-foot.xz)/vec2(r,r*.59);
	return exp2(-dot(q,q)*1.58)*(1.-smoothstep(.03,1.33,foot.y));
}

void fragment() {
	vec2 p = world.xz;
	float dist = length(fwidth(p));
	float near = 1.-smoothstep(.02,.16,dist);
	vec2 tile = abs(fract((p+.242)/vec2(2.42,2.079))-.5);
	vec2 edge = (.5-tile) * vec2(2.42,2.079);
	float joint = min(edge.x,edge.y);
	float scuff = grain(p*vec2(2.,6.))*.32 + grain(p*1.61)*.36 + grain(p*27.)*.32;
	float stone = hash(floor((p+.242)/vec2(2.42,2.079)));
	vec3 metal = mix(vec3(.436,.441,.569),vec3(.749,.71,.763),scuff);
	metal *= .861+.213*stone;
	float rim = (1.53-.93*p.x-p.y) * .732;
	float tip = step(.537,fract(dot(p,vec2(.73,-.68))/.844));
	float paint = max(stroke(rim-.537,.219)*tip,stroke(rim-.819,.039));
	float rail = stroke(rim-1.921,.039);
	float stencil = 1.-smoothstep(.42,.52,abs(fract(p.x*.481)-.5));
	float lane = stroke(p.y+4.486,.091)*stencil;
	lane += stroke(p.y+4.721,.018);
	paint = max(paint,lane);
	metal = mix(metal,vec3(.981,.938,.91),rail*.814);
	paint = max(paint,stroke(p.y+8.17,.029));
	paint = max(paint,stroke(p.y+8.61,.281)*step(.512,fract(p.x*.934)));
	paint *= smoothstep(.16,.42,scuff);
	metal = mix(metal,vec3(1.,.51,.01),paint);
	metal = mix(metal,vec3(.062,.075,.123),stroke(joint,.011)*.8*near);
	metal = mix(metal,vec3(1.,.98,.96),stroke(joint-.024,.009)*.71*near);
	vec2 screw = edge-vec2(.106);
	float hole = stroke(length(screw),.026);
	float rimlight = stroke(length(screw-vec2(0.,.032)),.031);
	metal += vec3(.294,.213,.157)*rimlight*near;
	metal *= 1.-.698*hole*near;
	float patina = grain(p*vec2(3.21,17.41));
	metal *= .926+.125*patina;
	metal *= 1.-.273*near*(1.-smoothstep(.0,.121,joint))*(1.-.84*patina);
	float shade = max(contact(p,tag,.693),contact(p,halo,.637));
	shade=max(shade,contact(p,torque,.839));
	metal *= 1.-.85*shade;
	float shimmer = pow(1.-max(dot(VIEW,NORMAL),0.),4.);
	if (evening) {
		metal *= mix(vec3(.69,.46,.88),vec3(1.,.731,.576),shimmer);
	}
	ALBEDO = metal;
	EMISSION = metal*vec3(.081,.096,.212)+vec3(.116,.127,.144)*shimmer;
}

void light() {
	DIFFUSE_LIGHT += mix(vec3(.113,.173,.348),vec3(.996,.875,.783),ATTENUATION);
}
