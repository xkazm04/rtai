shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float grit=16.;
uniform float light_power=2.65;
uniform float pulse=0.;
uniform vec3 gleam=vec3(.055,.91,.72);
uniform float aged=1.0;
varying vec3 local;
varying float mist;

float grain(vec2 h) {
	vec3 v=fract(h.xyx*vec3(.173,.127,.097));
	v+=dot(v,v.zxy+31.71);
	return fract((v.x+v.z)*v.y);
}
void vertex() {
	local=VERTEX*grit;
}
void fragment() {
	vec3 tone=COLOR.rgb;
	vec3 world_n=mat3(INV_VIEW_MATRIX)*NORMAL;
	float sky=smoothstep(-.4,.74,world_n.y);
	float incidence=clamp(dot(NORMAL,VIEW),0.,1.);
	float shine=smoothstep(.04,.21,incidence)*(1.-smoothstep(.21,.25,incidence));
	float gloss=1.-smoothstep(.12,.48,incidence);
	vec2 uv=local.xy+local.z*vec2(.31,.82);
	float g=grain(floor(uv))*0.48+grain(floor(uv*2.7))*.35+grain(floor(uv*.74))*.17;
	float mottled=1.-smoothstep(.63,1.52,length(fwidth(uv)));
	float chipped=smoothstep(.835,.91,g)*aged*mottled*(.55+gloss);
	float lamp=step(.93,tone.g);
	float violet=step(.94,tone.b)*step(.82,tone.r)*step(tone.g,.76);
	lamp+=violet;
	float warm=smoothstep(.13,.41,tone.g-tone.b)*step(.81,tone.r);
	vec3 base=mix(tone,vec3(.064,.037,.039),min(chipped,.73));
	base*=1.-.56*(1.-smoothstep(.02,.13,incidence));
	base*=1.+(g-.5)*.084*mottled;
	mist=smoothstep(22.,550.,length(VERTEX));
	mist=min(.96,mist*.75+smoothstep(27.,166.,length(VERTEX))*.18);
	ALBEDO=base;
	vec3 paint=base*mix(vec3(.182,.228,.413),vec3(.521,.597,.767),sky);
	paint+=shine*vec3(.062,.065,.09)+gloss*sky*vec3(.105,.18,.29);
	paint+=vec3(.132,.043,.005)*warm;
	paint+=light_power*lamp*tone*.81+gleam*pulse*(.24+.92*gloss);
	EMISSION=mix(paint,vec3(.197,.448,.874),mist);
}
void light() {
	float noon=dot(NORMAL,LIGHT);
	float ramp=.174*smoothstep(-.63,-.31,noon)+.55*smoothstep(-.07,.043,noon)+.19*smoothstep(.58,.65,noon);
	float shine=dot(reflect(-LIGHT,NORMAL),VIEW);
	DIFFUSE_LIGHT += vec3(1.,.923,.718)*ramp*(1.-mist)*ATTENUATION;
	SPECULAR_LIGHT += vec3(.146,.132,.108)*smoothstep(.88,.96,shine)*(1.-mist)*ATTENUATION;
}
