shader_type spatial;
render_mode specular_disabled;
varying vec3 world_p;
float noise2(vec2 uv) {
	vec3 q = fract(vec3(uv.xyx)*.1063);
	q += dot(q,q.yzx+35.331);
	return fract((q.x+q.z)*q.y);
}

float segment(vec2 v, vec2 a, vec2 b, float width, float feather) {
	vec2 dir = b-a;
	vec2 d = v-a;
	float u = clamp(dot(d,dir)/dot(dir,dir),0.,1.);
	return 1.-smoothstep(width,width+feather,length(d-dir*u));
}

float arrow(vec2 v,float w) {
	float tail = segment(v,vec2(0.,-.29),vec2(0.,.44),.099,w);
	float head = segment(vec2(abs(v.x),v.y),vec2(.31,-.168),vec2(.0,-.477),.089,w);
	return max(tail,head);
}

void vertex() { world_p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec2 v = world_p.xz;
	vec2 uv = v*.717;
	vec2 p = abs(fract(uv)-.5);
	float d = .5-max(p.x,p.y);
	float w = max(.001,length(fwidth(uv))*.6);
	float edge = smoothstep(.003,.003+w,d);
	float rivet = smoothstep(.009,.009+w,length(p-vec2(.452)));
	float grit = noise2(floor(uv*83.))*.019+noise2(floor(uv*18.))*.026;
	float salt = noise2(floor(uv*138.));
	float value = .49+.094*noise2(floor(uv));
	vec3 stone = vec3(.968,.861,.873)*(value+grit);
	float stop = segment(v,vec2(-20.,-6.055),vec2(-6.19,-6.055),.043,w);
	stop = max(stop,segment(v,vec2(-6.19,-6.055),vec2(-3.209,-1.416),.043,w));
	stop = max(stop,segment(v,vec2(-3.209,-1.416),vec2(-3.209,1.231),.043,w));
	stop = max(stop,segment(v,vec2(-3.209,1.231),vec2(-.329,3.122),.087,w));
	float traffic = segment(v,vec2(-16.1,-8.512),vec2(5.2,-8.512),.077,w);
	traffic = max(traffic,segment(v,vec2(-2.083,-8.513),vec2(-2.083,-17.126),.051,w));
	float street = max(stop,traffic);
	street = max(street,segment(v,vec2(1.088,1.278),vec2(2.893,2.369),.149,w));
	street = max(street,segment(v,vec2(1.088,1.278),vec2(1.089,2.799),.149,w));
	float paint = arrow((v+vec2(3.606,2.282))*1.13,w);
	paint = max(paint,arrow((v+vec2(1.128,5.252))*.87,w));
	vec2 stripes = abs(v+vec2(8.66,7.263));
	float zebra = step(stripes.y,1.01)*step(stripes.x,1.202)*step(.49,fract(v.x*2.35));
	float border = max(street,paint+zebra);
	float wear = (1.-.44*smoothstep(.931,.98,salt))*smoothstep(.0,.004,d);
	vec3 dye = mix(vec3(.995,.522,.031),vec3(.997,.964,.892),min(1.,paint+zebra));
	float tile = (.526+edge*.474)*(.38+rivet*.62);
	stone = mix(stone,dye,border*wear)*tile;
	ALBEDO = stone;
	EMISSION = stone*vec3(.291,.32,.5);
}
void light() { DIFFUSE_LIGHT += vec3(.713,.616,.473)*ATTENUATION; }
