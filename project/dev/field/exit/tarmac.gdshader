shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform vec3 buggy = vec3(0.);
uniform vec3 axle = vec3(1.,0.,0.);
uniform float brake = 0.;
uniform vec3 pink_car = vec3(0.);
uniform vec3 cyan_car = vec3(0.);
uniform sampler2D stone : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D glass : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float horn = 120.;
uniform vec4 line = vec4(0.,0.,0.,1.);

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float mark(float d, float halfwidth, float aa) {
	return 1. - smoothstep(halfwidth-aa, halfwidth+aa, abs(d));
}

float interval(float s, float period) {
	return (fract(s / period + .5)-.5) * period;
}

vec3 bounce(vec3 ray, vec2 p, vec3 grain) {
	float dir = sign(ray.x);
	float reach = min((10.42-dir*p.x)/max(abs(ray.x),.16),56.);
	float z = p.y + ray.z*reach;
	vec2 jiggle = (grain.rg-.24)*vec2(.73,.391);
	vec2 pane = vec2(z*.0714, 1.-(reach*ray.y)*.088)+jiggle;
	float seam = abs(fract(pane.x*5.)-.5);
	vec3 warm = vec3(1.,.345,.077);
	vec3 cool = vec3(.129,.546,1.);
	float casino = smoothstep(.16,.83,sin(z*.109));
	vec3 hue = mix(warm,cool,casino);
	vec2 uv = vec2(fract(pane.x),clamp(pane.y,.021,.976));
	uv += vec2(step(.4,sin(z*.016)),step(.0,dir));
	vec3 room = textureLod(glass,uv*.5,3.8+grain.b).rgb;
	float bay = smoothstep(1120.,1188.,z)*(1.-smoothstep(1484.,1540.,z));
	vec3 val = room*(.67+.55*seam)*mix(vec3(1.),vec3(.23,.813,1.18),bay);
	val += smoothstep(.38,.487,seam)*hue*(.023+.27*room.r);
	float strip = 1.-smoothstep(.043,.142,abs(pane.y-.877));
	vec3 glow = mix(vec3(1.,.032,.145),vec3(.103,.363,.997),bay);
	val += strip*mix(glow,hue,.36);
	float vicinity = 1.-smoothstep(22.,54.,reach);
	return val*(.215+.672*vicinity);
}

vec3 lamps(vec3 rel, vec3 lateral, vec3 forward, vec2 grain) {
	float x = dot(rel,lateral)+.408*(grain.x-.21);
	float z = dot(rel,forward);
	float distance = abs(z);
	float dx = abs(abs(x)-.871);
	float lens = exp(-dx*(3.46-.18*min(11.,distance)));
	float red = smoothstep(1.75,2.911,-z)*(1.-smoothstep(1.7,8.,-z));
	float white = smoothstep(1.81,3.6,z)*(1.-smoothstep(3.,13.,z));
	float fresnel = .19 + grain.y*1.35;
	vec3 c = red*vec3(1.186,.019,.002)+white*vec3(.39,.343,.211);
	float spill = smoothstep(.34,2.73,abs(x));
	return c*mix(lens,1.-spill,.21)*fresnel;
}

vec3 cues(float x, float s, vec2 aa) {
	float ahead = s-line.x;
	float dx = abs(x-mix(line.y,line.w,smoothstep(line.x,line.z,s)));
	float arrow = mark(interval(s+.67*dx,4.27),.392,aa.y)*mark(dx,1.028,aa.x);
	float fade = smoothstep(.95,5.32,ahead)*(1.-smoothstep(24.,42.,ahead));
	fade *= (1.-smoothstep(2721.,2735.,s))*(1.-smoothstep(line.z-1.,line.z+1.,s));
	vec3 green = vec3(.399,1.25,.057)*fade;
	vec3 light = green*(arrow+.08*mark(dx,1.25,aa.x));
	if(horn<33. && ahead > .0){
		float d = length(vec2(x-line.y,ahead*.87)) - .83*horn;
		float wave = mark(d,.267,aa.y)+.5*mark(d+2.34,.182,aa.y);
		float echo = smoothstep(.47,3.,ahead)*(1.-smoothstep(8.,33.,horn));
		light += wave*echo*vec3(.029,1.574,1.39);
	}
	return light;
}

float footprint(vec3 rel, vec3 lateral, vec3 forward, float spread) {
	vec2 point = abs(vec2(dot(rel,lateral),dot(rel,forward)));
	vec2 edge = max(point-vec2(1.115,1.861),vec2(.0));
	float tire = length(vec2(point.x-1.397,point.y-1.63));
	float body = .042+.958*smoothstep(.04,1.154,length(edge)*spread);
	float level = abs(dot(rel,cross(forward,lateral)));
	float occult = min(body,smoothstep(.21,.6,tire));
	return mix(occult,1.,smoothstep(.144,1.068,level));
}

vec3 grating(vec3 road, vec2 p, vec3 grain, vec2 aa) {
	float x = abs(p.x);
	float s = p.y;
	float border = mark(x-7.679,.143,aa.x);
	float gutter = mark(x-7.716,.217,aa.x);
	float cover = mark(interval(s,10.81),.681,aa.y);
	float edge = cover*gutter;
	float slit = mark(interval(s,.163),.041,aa.y)*border;
	float sediment = (.12+grain.r*.811)*gutter;
	vec3 cast = vec3(.092,.077,.081) * (.79+.76*grain.b);
	vec3 metal = cast*(1.-slit*.98);
	vec3 curb = mix(road,metal,edge);
	float dirty = smoothstep(.166,.537,grain.b);
	return curb * (1.-.77*dirty*sediment);
}

void fragment() {
	vec2 p = UV;
	float x = p.x;
	float s = p.y;
	vec3 lat = normalize(COLOR.rgb*2.-1.);
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz);
	if(n.y<.0)n=-n;
	vec3 fwd = normalize(cross(n,lat));
	vec3 view = normalize(CAMERA_POSITION_WORLD-world);
	vec3 r = reflect(-view,n);
	vec3 ray = vec3(dot(r,lat),dot(r,n),dot(r,fwd));
	vec2 tex = p*vec2(.1161,.083);
	vec3 g = vec3(texture(stone,tex).r,texture(stone,p*vec2(.204,.196)+vec2(.77,.428)).g,texture(stone,p*.036).b);
	float wet = smoothstep(.133,.385,g.r*.63+g.b*.47);
	vec2 aa = clamp(fwidth(p),vec2(.004),vec2(.72));
	float dash = mark(interval(s,8.),1.79,aa.y)*mark(abs(x)-2.666,.072,aa.x);
	float edge = mark(abs(x)-7.19,.084,aa.x);
	float seam = mark(abs(x)-7.743,.013,aa.x);
	vec3 asphalt = vec3(.012,.017,.031)*(.61+g.r*1.71);
	asphalt += vec3(.46,.395,.235)*max(dash,edge)*smoothstep(.145,.318,g.g);
	asphalt *= 1.-seam*.85;
	asphalt = grating(asphalt,p,g,aa);
	float checker = mod(floor(x*1.5)+floor(s*1.5), 2.);
	asphalt = mix(asphalt,vec3(.03+checker*.9),mark(s-2736.,1.333,aa.y));
	vec3 sheen = bounce(ray,p,g);
	sheen += vec3(.42,.131,.078)*mark(abs(x)-6.76,.22,.464);
	sheen += vec3(.36,.059,.112)*mark(abs(x)-6.319,.046,.117);
	vec3 aim = normalize(cross(n,axle));
	vec3 light = lamps(world-buggy,axle,aim,g.xy);
	light.r *= 1.+.938*brake;
	light.g += light.r*.021*brake;
	light += lamps(world-pink_car,lat,fwd,g.yx);
	light += lamps(world-cyan_car,lat,fwd,g.xy);
	vec3 offset = world-cyan_car;
	float skirt = 1.-smoothstep(.04,.571,abs(abs(dot(offset,lat))-1.483));
	skirt *= (1.-smoothstep(.717,1.52,abs(dot(offset,fwd))));
	skirt *= (1.-smoothstep(.0,.719,abs(dot(offset,n))));
	light += vec3(.011,.479,.913)*skirt*(.21+g.r*1.663);
	vec3 guide = cues(x,s,aa)*(.394+g.r*2.821);
	float grit = (.093+.931*wet)*(1.-.694*smoothstep(7.43,7.77,abs(x)));
	float contact = footprint(world-buggy,axle,aim,1.);
	contact *= footprint(world-pink_car,lat,fwd,1.129)*footprint(world-cyan_car,lat,fwd,1.129);
	vec3 glow = (light+sheen*grit*(.47+g.g*1.341)+guide)*contact;
	ALBEDO = asphalt*(.063+.937*contact);
	ROUGHNESS = mix(.68,.341,wet);
	METALLIC = .138;
	SPECULAR = .183*contact;
	EMISSION = glow;
}
