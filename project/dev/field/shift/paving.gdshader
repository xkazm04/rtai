shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D boards : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D rug : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 world;
varying vec3 up;

void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up = NORMAL;
}

vec3 deck(vec2 atlas, vec2 st) {
	vec2 f = fract(st);
	return textureGrad(boards, atlas*.5+.009+.482*f, dFdx(st)*.482, dFdy(st)*.482).rgb;
}

vec2 local_uv(vec2 p, vec2 center, float angle, vec2 half_size) {
	float s=sin(angle);
	float c=cos(angle);
	return mat2(vec2(c,s),vec2(-s,c))*(p-center)/half_size;
}

float rect(vec2 p) { return max(abs(p.x),abs(p.y)); }

// A worn carpet has a narrow fray and casts a dark line onto the boards.
void carpet(vec2 local, float repeats, inout vec3 base, inout float nap) {
	float d = rect(local);
	if(d < 1.035) {
		vec2 uv = (local*.5+.5)*vec2(1.,repeats);
		vec3 tex = texture(rug,uv).rgb;
		float fringe = step(.517,fract(local.x*99.526));
		float edge = 1.-smoothstep(.988,1.008,d);
		base = mix(base,vec3(.029,.008,.013),.527*(1.-smoothstep(.99,1.034,d)));
		tex += vec3(.145,.044,.012)*fringe*step(.977,abs(local.y));
		base = mix(base,tex*vec3(1.02,.859,.674),edge);
		nap = max(nap,edge);
	}
}

float segment(float x, float center, float width) {
	return 1.-smoothstep(width,width+max(.002,fwidth(x)),abs(x-center));
}

vec3 promenade(vec2 p, vec3 base, vec3 iron) {
	vec2 zoning=local_uv(p,vec2(-18.994,-9.047),.03,vec2(2.139,2.628));
	float band=rect(zoning);
	float plate=max(segment(band,1.,.017),segment(band,.915,.005));
	float dashed=step(.434,fract((p.x+p.y)*2.59));
	float panel=rect(local_uv(p,vec2(-15.084,-15.86),.0,vec2(2.648,1.357)));
	plate=max(plate,max(segment(panel,1.,.017),dashed*segment(panel,.894,.023)));
	vec2 corner=abs(zoning)-.908;
	float pins=1.-smoothstep(.024,.031,length(corner));
	vec3 brass=iron*.563+vec3(.249,.126,.041);
	return mix(base,brass,max(plate,pins));
}

void fragment() {
	vec2 p = world.xz;
	vec2 planks = p*vec2(.332,.363);
	vec3 wood = deck(vec2(0.),planks);
	vec3 iron = deck(vec2(1.,0.),p*.447);
	vec3 marble = deck(vec2(0.,1.),p*.374);
	vec3 base = wood;
	float nap = 0.;
	float metal = .092;

	if(up.y < .56) {
		base = mix(COLOR.rgb,iron,.46);
		metal = .44;
	} else {
		// Inlaid brass frames around the gaming floor and boarding stairs.
		float aisle = rect(local_uv(p,vec2(-3.78,-10.65),0.,vec2(8.61,4.87)));
		float vent = rect(local_uv(p,vec2(-3.04,-6.57),.107,vec2(1.084)));
		wood = mix(wood,iron,step(p.x,-12.58)*step(p.y,-5.121)*.971);
		if(aisle<1. || p.y>5.33) {
			base = marble*1.12;
			metal = .184;
		} else {
			base = wood;
		}
		if((p.y>-4.495 && p.y<5.395) || p.x>6.36 || p.y>9.2) {
			base = iron;
			metal = .482;
		}
		if(abs(aisle-1.)<.012 || abs(aisle-.97)<.004) {
			base = vec3(.382,.233,.047)+iron;
			metal = .742;
		}
		if(p.x< -12.284) {
			base=promenade(p,base,iron);
		}
		if(vent<1.) {
			base = deck(vec2(1.),local_uv(p,vec2(-3.04,-6.57),.107,vec2(1.084))*.5+.5);
			metal = .652;
		}
		carpet(local_uv(p,vec2(.94,7.393),-.006,vec2(4.05,1.978)),1.,base,nap);
		carpet(local_uv(p,vec2(-3.111,.957),.0,vec2(1.053,4.229)),2.,base,nap);
		carpet(local_uv(p,vec2(-4.504,-10.346),-.129,vec2(2.306,1.789)),1.,base,nap);
		carpet(local_uv(p,vec2(1.416,-12.532),.084,vec2(2.46,1.848)),1.,base,nap);
		carpet(local_uv(p,vec2(-11.336,-12.92),-.033,vec2(2.63,1.755)),1.,base,nap);
		carpet(local_uv(p,vec2(-9.967,-16.282),-.027,vec2(2.105,1.032)),1.,base,nap);
		carpet(local_uv(p,vec2(3.757,-16.667),.147,vec2(1.962,1.211)),1.,base,nap);
	}
	float grain = dot(base,vec3(.39,.46,.15));
	ALBEDO = base;
	ROUGHNESS = mix(.462+.21*grain,.853,nap);
	METALLIC = metal*(1.-nap);
	SPECULAR = mix(.317,.101,nap);
	EMISSION = base*vec3(.046,.018,.079);
}
