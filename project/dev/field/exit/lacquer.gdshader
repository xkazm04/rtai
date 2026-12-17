shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform float run;
uniform float brake;
uniform vec3 pull;
instance uniform float hide = 0.;
instance uniform float team = 0.;
uniform sampler2D rust : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D city : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 local;
varying vec3 normal_local;
varying vec3 location;

void vertex() {
	if(UV2.x>10.5 && UV2.x<11.5){
		float free_link = 1.-pow(min(1.,abs(VERTEX.x)/.56),2.);
		VERTEX += pull*free_link;
	}
	local = VERTEX;
	normal_local = NORMAL;
	location = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

float stripe(float v,float width) {
	return 1.-smoothstep(width-.008,width+.008,abs(v));
}

vec3 reflection(vec3 direction) {
	vec2 arc = vec2(atan(direction.z,direction.x)*.15915494,.5-asin(clamp(direction.y,-1.,1.))*.31831);
	vec3 town = textureLod(city,arc,1.874).rgb;
	vec3 ray = normalize(direction);
	float truss = sin(run*.72+ray.y*21.+ray.x*2.7+.047*location.z);
	float rib = smoothstep(.804,.944,truss)*smoothstep(.0,.45,abs(ray.x));
	vec3 neon = mix(vec3(1.,.112,.066),vec3(.143,.586,1.),smoothstep(-.8,.4,ray.x));
	float angle = dot(ray,normalize(vec3(.39,.724,-.41)));
	float patch = smoothstep(.872,.985,angle);
	return town*1.12+neon*rib*.916+vec3(.438,.625,1.)*patch;
}

vec3 livery(vec3 base, vec3 grain) {
	if(team>.5){
		float x = local.x;
		float y = local.y;
		float z = local.z;
		float band = stripe(x-.498,.129)+stripe(x-.258,.036);
		float aeroline = stripe(y-.721+.087*z,.095);
		if(team>1.5){
			band = stripe(x+.43,.143)+stripe(x+.704,.033);
			aeroline = stripe(y-.903-.072*z,.091);
		}
		float flank = smoothstep(1.163,1.364,abs(x));
		float racing = mix(band,aeroline,flank);
		vec3 hue = mix(base,vec3(.943,.891,.726),racing);
		return hue*(.714+.281*grain);
	}
	float x = abs(local.x);
	float z = local.z;
	float bars = max(stripe(x-.274,.217),stripe(x-.575,.026));
	vec3 paint = mix(base,vec3(.019,.017,.031),bars);
	paint = mix(paint,vec3(.324,.048,.019),stripe(x-.636,.009));
	float flank = smoothstep(1.19,1.32,x)*stripe(z-.121,1.027);
	float hazard = smoothstep(.13,.161,cos(z*11.-local.y*6.86));
	vec3 band = mix(vec3(.024,.022,.021),vec3(.922,.279,.023),hazard);
	paint = mix(paint,band,flank*.91);
	float exposed = 1.-smoothstep(.16,.364,grain.r);
	float erosion = smoothstep(.04,.44,local.y)*exposed;
	paint = mix(paint,vec3(.037,.022,.017),erosion*.87);
	return paint*clamp(grain*vec3(.91,.957,1.04)+.33,.25,1.18);
}

void fragment() {
	if(hide>.0) {
		float threshold = fract(52.982 * fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
		if (threshold < hide) { discard; }
	}
	int role = int(UV2.x+.5);
	vec3 base = COLOR.rgb;
	vec3 painted = base;
	vec2 panel = vec2(local.x+.518*local.y,local.z-.677*local.y);
	vec3 material = texture(rust,panel*.287).rgb;
	float rough = .224;
	float metal = .424;
	float env = .441;
	float varnish = .577;
	vec3 glow = vec3(.0);
	if(role==1 || role==7){
		rough = role==1?.664:.612;
		if (UV2.y>.5) {
			float width = abs(local.x);
			float crosscut = fract(atan(local.y,local.z)*6.3662+width*2.7);
			float channel = smoothstep(.383,.465,abs(fract(width*10.82)-.5));
			float groove = max(channel,smoothstep(.367,.449,abs(crosscut-.5)));
			painted *= 1.-.73*groove;
			rough = mix(.482,.866,groove);
		}
		metal = .054;
		varnish = .031;
		env = .067;
		painted *= .7+material*.335;
	} else if(role==2 || role==11) {
		rough = .178+.11*material.b;
		metal = .819;
		env = .848;
		painted *= .661+material*.422;
	} else if(role==3) {
		rough = .128;
		metal = .475;
		env = .734;
		painted *= .732;
	} else if(role==4) {
		float rib = .57+.33*sin(local.y*167.)+.097*sin(local.x*261.);
		glow = vec3(1.59,.003,.001)+vec3(1.61,.024,.004)*rib;
		if(local.y>.54 && local.z>2.39)glow += vec3(3.84,.086,.013)*brake*(.64+.47*rib);
		painted*=.61;
	} else if(role==8) {
		glow = vec3(3.73,2.733,1.593);
	} else if(role==5) {
		rough = .36;
		metal = .631;
		env = .312;
	} else if(role==6) {
		painted = livery(base, material);
		rough = .179+.174*(1.-material.g);
		metal=.608;
		env=.874;
		if(team>.5){
			metal=.438;
			env=.684;
			glow += painted*.219;
		}
	} else if(role==12){
		vec3 buff = texture(rust,panel*1.27).rgb;
		float crack = 1.-smoothstep(.194,.472,buff.g);
		float wear = smoothstep(.267,.972,material.g);
		vec3 foil = vec3(.23,.194,.154)+buff*.341;
		painted = mix(foil,vec3(.098,.029,.012),crack);
		painted = mix(painted,base,wear*.411);
		rough=.168+.216*crack;
		metal=.941;
		env=1.31;
	} else if(role==15){
		glow = painted*1.46;
		metal=.211;
		env=.16;
	} else if(role==13){
		float warn = smoothstep(-.116,.116,cos(local.x*16.133-local.y*8.));
		vec3 enamel = mix(vec3(.917,.041,.013),vec3(.959,.846,.542),warn);
		float edge_wear = smoothstep(.124,.349,material.r);
		painted = mix(vec3(.163,.029,.012),enamel,.22+.665*edge_wear);
		rough = .39;
		metal = .322;
		glow = painted*.15;
	} else if(role==14){
		float rotating = UV2.y==0.?1.:.56+.42*cos(run*2.166+UV2.y*1.57);
		glow = vec3(4.761,1.451,.031)*rotating;
	} else if(role==10) {
		painted = base;
		metal = .144;
		glow = painted*.26;
	}
	vec3 n = NORMAL * (FRONT_FACING ? 1. : -1.);
	NORMAL = n;
	vec3 direction = (INV_VIEW_MATRIX * vec4(reflect(-VIEW,n),0.)).xyz;
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	float fresnel = .197 + pow(edge,2.452)*.737;
	glow += reflection(direction) * env * fresnel;
	vec3 sun = mix(vec3(1.,.236,.042),vec3(1.,.041,.329),smoothstep(.32,.954,sin(run*.341)));
	float sweep = dot(direction,normalize(vec3(-.26,.842,.377)));
	glow += sun*env*(.042+.49*smoothstep(.844,.944,sweep));
	float recess = 1.-.67*(1.-smoothstep(.296,.794,local.y));
	if(role==6 || role==5 || role==2)painted *= recess;
	ALBEDO = painted;
	ROUGHNESS = rough;
	METALLIC = metal;
	CLEARCOAT = varnish*.453;
	CLEARCOAT_ROUGHNESS = .18;
	EMISSION = glow;
}
