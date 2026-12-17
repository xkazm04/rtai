shader_type spatial;
render_mode ambient_light_disabled,specular_disabled;
uniform sampler2D rug : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 world;
float hash(vec2 p){
	vec3 q=fract(vec3(p.xyx)*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=world.xz;
	vec2 planks=p*vec2(.48,2.1);
	vec2 panel=fract(planks);
	vec2 d=min(panel,1.-panel);
	float board=hash(floor(planks));
	float grain=hash(floor(p*vec2(15.,70.)));
	float seam=smoothstep(.0,.017,min(d.x,d.y*.52));
	vec3 wood=mix(vec3(.049,.012,.024),vec3(.306,.118,.074),board*.76+grain*.21)*(.25+.75*seam);
	vec3 base=wood;
	float edge=abs(p.x+.21);
	float path=abs(p.y+8.33);
	vec2 weave=vec2((p.x+.21)/2.07+.5,(p.y+4.)/3.2);
	float coverage=1.-step(1.034,edge);
	if(p.x<-.79&&path<1.17){
		coverage=1.;
		weave=vec2((p.y+8.33)/2.34+.5,p.x/3.14);
	}
	if(p.y>5.461&&p.y<9.214&&abs(p.x-.84)<4.83){
		coverage=1.;
		weave=vec2((p.x+3.99)/4.83,(p.y-5.461)/3.753);
	}
	if(p.y<5.461&&p.y> -3.5&&abs(p.x+3.1)<1.17){
		coverage=1.;
		weave=vec2((p.x+3.1)/2.34+.5,p.y/3.88);
	}
	if(p.y< -11.71&&p.y> -14.48&&p.x> -2.3){
		coverage=1.;
		weave=vec2((p.y+14.48)/2.77,(p.x+2.3)/3.317);
	}
	vec3 textile=texture(rug,weave).rgb;
	base=mix(wood,textile,coverage*.893);
	float shimmer=smoothstep(.804,.958,grain);
	base+=vec3(.048,.019,.011)*shimmer;
	vec3 up=mat3(INV_VIEW_MATRIX)*NORMAL;
	base=mix(COLOR.rgb,base,step(.6,up.y));
	ALBEDO=base;
	EMISSION=base*vec3(.286,.202,.331)+vec3(.009,.004,.015);
}
