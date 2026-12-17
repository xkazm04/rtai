shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D pane : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float beat;
varying vec3 world;

void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

float n(vec2 p){
	vec3 q=fract(vec3(p.xyx)*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
	vec2 id=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(n(id),n(id+vec2(1.,0.)),u.x),mix(n(id+vec2(0.,1.)),n(id+1.),u.x),u.y);
}

float plume(vec2 p, float seed) {
	vec2 d=p*vec2(.714,1.67);
	float r=length(d);
	float h=length(vec2(d.x, d.y*.353));
	float peak=sin(17.*h-6.57*beat+seed*3.)*.5+.5;
	return exp(-r*.34)*peak*.413+(1.-smoothstep(.16,1.364,r-.395*seed))*.72;
}

float box_sdf(vec2 p, vec2 c, vec2 dim) {
	vec2 d=abs(p-c)-dim;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.);
}

float distance_to_park(vec2 p) {
	float d=box_sdf(p,vec2(-.316,7.523),vec2(5.656,2.316));
	d=min(d,box_sdf(p,vec2(-3.119,.9),vec2(1.658,4.307)));
	d=min(d,box_sdf(p,vec2(-7.538,-11.265),vec2(14.342,6.231)));
	d=min(d,box_sdf(p,vec2(.416,-11.63),vec2(6.388,8.225)));
	return d;
}

vec3 quayside(vec2 p, float w) {
	float d=distance_to_park(p);
	float span=max(0.,max(p.y-5.217,-3.381-p.y))+max(0.,abs(p.x+3.119)-3.716);
	float light_pier=abs(fract((p.y+3.263)/3.365+.5)-.5);
	float light_edge=abs(fract((p.x+5.84)/3.165+.5)-.5);
	float pitch=mix(light_pier,light_edge,smoothstep(.04,.278,span));
	float sparkle=exp(-abs(pitch+w*.115)*12.21)*exp(-clamp(d,0.,20.)*1.054);
	float ripple=sin(d*13.984-beat*3.47+2.617*w);
	vec3 gold=vec3(.615,.191,.031)*sparkle*(.474+w*.625+.237*ripple);
	vec3 fringe=vec3(.018,.19,.16)*exp(-abs(d)*3.78)*(.7+.419*ripple);
	return (gold+fringe)*smoothstep(.0,.234,d);
}

float shard(vec2 p, float seed) {
	vec2 cell = floor(p);
	float shift = n(cell + vec2(41.7,21.5));
	vec2 local = (fract(p)-.5) * vec2(.634,1.941);
	float size = .224 * smoothstep(.64,.951,shift);
	float energy = max(0.,sin(beat*2.853+seed+shift*42.3));
	return (1.-smoothstep(.001,.043+size,length(local)))*energy*energy;
}

float bow_wave(vec2 p, float w) {
	float route=beat*.073-1.36;
	vec2 skiff=vec2(-7.3+18.47*sin(route),-22.39+.623*cos(route));
	vec2 facing=normalize(vec2(18.47*cos(route),-.62*sin(route)));
	vec2 q=(p-skiff)*mat2(facing,vec2(facing.y,-facing.x));
	float d=abs(q.y)-.763+.227*max(q.x,0.)-.264*max(-q.x,0.);
	float froth=sin(d*19.4+beat*6.79+w*3.49);
	return exp(-abs(d+ .112*w)*3.73)*exp(-abs(q.x+.318)*.36)*(.427+.272*froth);
}

void fragment(){
	vec2 p=world.xz*vec2(1.316,5.17);
	float a=noise(p+vec2(beat*.27,beat*.68))+.34*noise(p*2.7-vec2(beat,-beat*.38));
	float b=noise(p*.51*.77+vec2(beat*.32,-beat*.4));
	float detail=noise(p*2.577+vec2(-.327, .956)*beat);
	float wave=a*.435+b*.382+detail*.228;
	float glint=smoothstep(.729,.839,wave);
	vec3 dir=normalize(world-CAMERA_POSITION_WORLD);
	float u=atan(dir.x,dir.z)/6.283185*5.+.14*(wave-.45);
	vec3 mirrored=texture(pane,vec2(u,.73+dir.y*.23+(a-.6)*.426)).rgb;
	float bank=noise(world.xz*.19);
	vec3 base=mix(vec3(.003,.052,.059),vec3(.014,.229,.198),bank*wave*1.51);
	float streak=pow(max(0.,sin(world.x*.986+wave*1.33)),8.);
	vec3 source=mix(vec3(.016,.626,.551),vec3(1.,.386,.133),streak);
	float spill=plume(world.xz-vec2(-.346,-26.933),a)+plume(world.xz-vec2(12.628,-26.933),b);
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(.186*(b-.48),1.,.231*(a-.62)));
	ALBEDO=base;
	METALLIC=.912;
	ROUGHNESS=.264+.085*wave;
	SPECULAR=.354;
	EMISSION=base*.87+mirrored*.277+glint*source*.82+vec3(.012,.417,.352)*spill;
	vec2 broken = world.xz*vec2(2.2,5.3) + .36*vec2(a,b);
	EMISSION += shard(broken, 2.7)*source*2.05;
	EMISSION += shard(broken*1.77, wave)*vec3(.241,.839,.816);
	EMISSION+=quayside(world.xz,wave-.47)+vec3(.117,.583,.528)*bow_wave(world.xz,a-.617);
}
