shader_type spatial;
render_mode cull_disabled;
uniform sampler2D masonry : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scene : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D skyline : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float time;
instance uniform float variation = 0.;
varying vec3 local;
void vertex() {
	local = VERTEX;
}
void fragment() {
	vec3 base = COLOR.rgb;
	vec3 light = vec3(0.);
	float depth = length(VERTEX);
	float role = round(UV2.x);
	float facing = clamp(dot(VIEW,NORMAL),0.,1.);
	float theater = .5+.5*sin(variation*21.+time*.742);
	float glint = min(.7, pow(1.-facing,2.3));
	float shadow = smoothstep(.13,1.6,local.z);
	float gloss = .62;
	if (role==1.) {
		vec2 uv = vec2((local.x+local.z+variation)*.134,local.y*.134);
		base = texture(masonry,uv).rgb*.92 + vec3(.034,.009,.024);
		light = base * (.117 + .26 * theater);
	} else if (role==2.) {
		light = base * (1.72 + .34*theater);
	} else if (role == 3. || role == 4.) {
		float slot = round(UV2.y);
		float column = floor((local.x+6.88)/(slot==3.?6.88:4.58667));
		float offset = step(.537,fract(column*.329+variation*1.71));
		float poster = mod(slot+offset*step(3.5,role),4.);
		vec2 box = vec2(mod(poster,2.),floor(poster*.5));
		vec3 view = (vec4(VIEW,0.) * VIEW_MATRIX * MODEL_MATRIX).xyz;
		float volume = .088 + .043*variation;
		vec2 uv = UV*.771+.112+vec2(-view.x,view.y)*volume;
		uv.x = mix(uv.x, 1.-uv.x,step(.47,fract(variation+.473*column)));
		uv=clamp(uv,vec2(.007),vec2(.993));
		vec3 lamp = texture(scene, (uv+box)*.5).rgb;
		vec2 edge = smoothstep(vec2(0.),vec2(.19),min(UV,1.-UV));
		vec3 bounce = texture(skyline,vec2(variation+view.x*.028, .481+view.y*.17)).rgb;
		float blind = .5+.5*sin(variation*38.+floor(UV2.y)*6.19+local.y*.023);
		float room = .5+.5*sin(column*5.41+variation*21.35);
		float power = role == 3. ? 1.26+room*.92 : .251 + 1.86*blind;
		light = lamp * power * (.76+.328*theater)*(.69+edge.x*edge.y*.731);
		light += bounce * (.094+glint*.309);
		base = vec3(.003,.004,.009);
		gloss = .323;
	} else if (role==7.) {
		light = base * (2.43 + .64*theater);
		gloss = .236;
	} else if (role==5.) {
		light = base * (.55 + .483*theater);
	} else if (role==6.) {
		base = mix(base,vec3(.291,.192,.134),step(.872,fract(local.x*.943)));
		light = base * (.16+theater*.18);
	} else {
		light = base * vec3(.694,.372,.138) * (shadow+.26)*theater;
		gloss = .424;
	}
	ALBEDO = base*(.513+shadow*.238);
	EMISSION = light * (1.-.52*smoothstep(28.,142.,depth));
	ROUGHNESS = gloss;
	METALLIC = role==0. ? .57 : .05;
}
