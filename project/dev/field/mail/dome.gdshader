shader_type sky;
uniform float clock=0.;

float hash(vec2 p){
	vec3 z=fract(p.xyx*vec3(.1031,.11369,.13787));
	z+=dot(z,z.yzx+19.19);
	return fract((z.x+z.y)*z.z);
}
float noise(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),
	           mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
float fork(vec2 uv) {
	float x=uv.x+.037*noise(vec2(uv.y*13.,.11))+.047*noise(vec2(uv.y*34.,.7));
	x+=.012*noise(vec2(uv.y*142.,.3))+.004*noise(vec2(uv.y*369.,.1));
	return (1.-smoothstep(.00045,.00175,abs(x)))+.42*exp(-abs(x)*167.);
}
float bank(vec2 uv) {
	float v=0.;
	float weight=.461;
	for(int i=0;i<7;i++){
		v+=weight*noise(uv);
		uv=mat2(vec2(.842,1.948),vec2(-1.949,.842))*uv+vec2(3.229,6.413);
		weight*=.544;
	}
	return v;
}
vec3 skyline(vec2 uv,vec3 sky){
	// Distant high rises behind the last physical block.
	float x=uv.x*38.;
	float tower=floor(x);
	float h=hash(vec2(tower,2.4));
	float height=.043+.134*h;
	float front=1.-smoothstep(.2,.206,abs(fract(x)-.5)*.49);
	float block=front*(1.-smoothstep(height-.003,height,uv.y));
	float lit=hash(vec2(floor(x*7.),floor(uv.y*246.)));
	vec3 haze=vec3(.039,.066,.148)*(.689+.29*h);
	haze+=vec3(.046,.047,.107)*smoothstep(.804,.974,lit);
	vec2 signal_pos=vec2(fract(x)-.5,uv.y-height)*vec2(.026,1.);
	haze+=vec3(.206,.026,.153)*exp(-length(signal_pos)*394.);
	return mix(sky,haze,block*.864*smoothstep(-.123,.013,uv.y));
}
void sky(){
	vec2 uv=vec2(atan(EYEDIR.x,-EYEDIR.z), asin(clamp(EYEDIR.y,-1.,1.)));
	vec2 tex=vec2(uv.x*5.-clock*.026,uv.y*5.7);
	float cycle=mod(clock,7.194);
	float flash=max(exp(-cycle*2.08),.537*exp(-abs(cycle-.474)*10.127));
	float sign_flip=cos(floor(clock/7.194)*PI);
	float burst=.112*sign_flip;
	float broad=bank(tex-2.17);
	float billow=bank(tex*2.7+vec2(broad,.5*broad));
	float n=broad+.51*billow;
	float glow=exp(-length(uv-vec2(burst,.329))*8.127);
	glow+=.464*exp(-length(uv+vec2(.154,-.241))*7.485);
	float light=smoothstep(.57,.881,n);
	vec3 sky=mix(vec3(.002,.003,.011),vec3(.031,.063,.151),light*.632+.082);
	sky+=vec3(.245,.433,.867)*glow*(.416+flash)*(.17+.433*smoothstep(.437,.631,billow))*light;
	float edge=1.-smoothstep(.0,.053,abs(n-.814));
	sky+=vec3(.069,.121,.277)*glow*edge;
	uv.x*=sign_flip;
	float spark=fork(uv-vec2(.13,.0));
	spark+=.474*fork(vec2(uv.x-.141-.582*(uv.y-.319),uv.y*.712))*(1.-smoothstep(.27,.32,uv.y));
	sky+=spark*flash*vec3(.831,1.113,2.327)*smoothstep(.156,.354,uv.y)*(1.-smoothstep(.394,.467,uv.y));
	uv.x*=sign_flip;
	COLOR=skyline(uv,mix(vec3(.047,.075,.153),sky,smoothstep(-.072,.232,uv.y)));
}
