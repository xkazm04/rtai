shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec2 world;
uniform vec2 player;
uniform vec2 hub;
uniform vec3 left;
uniform vec3 right;
uniform float heat;

float hash(vec2 p){
	vec3 v=fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float grain(vec2 p) {
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	vec2 i=floor(p);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float stripe(float d, float width) {
	return 1.-smoothstep(width,width+max(.005,fwidth(d)),abs(d));
}
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}
void fragment() {
	vec2 p=world;
	float r=length(p);
	float angle=atan(p.y,p.x);
	float grit=grain(p*5.)*.32+grain(p*23.)*.32+grain(p*83.)*.36;
	float g=grain(p*.77)*.28+grit*.72;
	vec2 grid=abs(mod(p+.001,3.)-1.5);
	float seam=min(grid.x,grid.y);
	float scuff=grain(p*vec2(3.,41.));
	vec3 concrete=mix(vec3(.30,.206,.206),vec3(.98,.687,.43),g);
	float patches = grain(p*vec2(1.37,2.1))*.42+grain(p*vec2(.31,.44))*.33+grit*.25;
	float damage = 1.-smoothstep(.325,.39,patches);
	float runoff = smoothstep(.49,.53,patches)*(1.-smoothstep(.54,.57,patches));
	concrete *= (.86+.27*scuff)*mix(1.,.37,damage);
	concrete *= .82+.22*hash(floor((p-1.5)/3.));
	vec3 ink=vec3(.05,.032,.053);
	vec3 gold=vec3(1.,.47,.026);
	float paint=smoothstep(.285,.426,g*.55+patches*.45);
	float hatch=step(.5,fract(angle*42./PI+(r-11.)*.87));
	vec3 c=mix(concrete,ink,stripe(r-11.58,.49)*paint);
	c=mix(c,gold,hatch*stripe(r-11.58,.36)*paint);
	c=mix(c,ink,stripe(r-10.93,.038)*paint);
	float dashes=step(.5,fract(angle*32./PI));
	float lane=stripe(abs(p.x)-4.5,.063)*step(5.,abs(p.y))*step(r,10.8);
	float line=max(lane,max(stripe(r-4.45,.075),stripe(r-4.78,.09)*dashes));
	c=mix(c,vec3(1.,.872,.585),line*paint);
	c=mix(c,ink,stripe(r-1.46,.11)*paint);
	c=mix(c,gold,stripe(r-1.21,.045)*paint);
	float crosswalk = stripe( abs(p.x) - 7.3, .76 )*step(.535,fract((p.y+.6)*.936));
	c=mix(c,gold,crosswalk*paint*step(r,10.76)*.85);
	float drag = stripe(abs(p.y-.29*p.x-3.)-.57,.16)*smoothstep(.41,.6,scuff)*.46;
	c=mix(c,ink,drag);
	c=mix(c,ink,stripe(seam,.009+grit*.01)*.72);
	c*=.83+.18*grit+.16*scuff;
	c*=1.-.44*stripe(max(grid.x,grid.y)-.091,.02)*step(max(grid.x,grid.y),.119);
	float light = 1.-smoothstep(.02,.83,abs(p.x-.55*p.y+.21)*.17);
	float glint = smoothstep(.51,.65,scuff*.49+patches*.27+grit*.24);
	float near_rivet = 1.-smoothstep(.13,.96,distance(p,player));
	float foot = min(distance(p,left.xz), distance(p,right.xz));
	float ao = 1. - .54*near_rivet - .23*(1.-smoothstep(.1,2.9,distance(p,hub)));
	ao *= .43+.57*smoothstep(.15,1.12,foot);
	c *= ao;
	c += (glint+runoff*.43)*light*vec3(.89,.37,.09)*ao;
	ALBEDO=c*vec3(1.12,.98,.91);
	EMISSION=c*vec3(.246,.198,.367)+vec3(.014,.007,.023);
	EMISSION+=vec3(.83,.075,.016)*heat*stripe(r-11.02,.04);
}
void light() {
	DIFFUSE_LIGHT+=ALBEDO*ATTENUATION*vec3(.81,.66,.55);
}
