shader_type sky;

// Layered, deliberately blocky weather, anchored to the sky so a pan never swims.
uniform vec3 lunar_direction = vec3(.166, .224, -.96);
uniform float lunar_radius = .088;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.1057,.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.y)*v.z);
}

float noise(vec2 p) {
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	vec2 i = floor(p);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),
			mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}

float clouds(vec2 p) {
	return noise(p)*.54 + noise(p*2.7+.7)*.23 + noise(p*5.2)*.15 + noise(p*11.)*.08;
}

vec3 moon(vec3 dir, vec3 base) {
	vec3 axis = normalize(lunar_direction);
	vec3 side = normalize(cross(axis,vec3(0.,1.,0.)));
	vec2 p = vec2(dot(dir,side),dot(dir,cross(side,axis))) / lunar_radius;
	float r = length(p);
	if (r < 1.) {
		float surface = clouds(p*3.+vec2(1.,15.));
		float basalt = step(.525,surface) + .47*step(.61,surface);
		float edge = smoothstep(.89,1.,r);
		vec3 hue = mix(vec3(.266,.93,.184),vec3(.032,.42,.154),basalt*.61);
		return hue*(1.+.26*edge) + vec3(.12,.06,.12)*edge;
	}
	return base + vec3(.053,.184,.073)*exp(-4.2*(r-1.));
}

void sky() {
	vec3 d = normalize(round(EYEDIR * 520.));
	float mist = smoothstep(-.02,.52,d.y);
	vec3 c = mix(vec3(.042,.521,.298),vec3(.001,.034,.021),pow(mist,.46));
	float star = hash(round(d.xy*289.) + round(d.z*192.));
	c += step(.99949,star)*vec3(.252,.39,.27)*mist;
	if(dot(d,lunar_direction) > .84) {
		c = moon(d,c);
	}
	vec2 plane = d.xz / max(.05, d.y+.14);
	float shape = clouds(plane * vec2(.93,1.52)+4.);
	float cloud = step(.541,shape)*.43 + step(.58,shape)*.48 + step(.66,shape)*.09;
	c += vec3(.024,.098,.052)*cloud*smoothstep(.04,.31,d.y);
	for(int i=0; i<3; i++){
		float n = float(i);
		float ridge = .016 + clouds(d.xz*4.74 + n*133.)*.157 - n*.034;
		if (d.y < ridge) {
			c = mix(vec3(.019,.235,.137),vec3(.003,.065,.044), n*.32);
			c += vec3(.009,.17,.086)*smoothstep(0.,.11,ridge-d.y);
		}
	}
	COLOR = c;
}
