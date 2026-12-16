shader_type canvas_item;
render_mode unshaded;
uniform float shift;
uniform float clock;
uniform bool front;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p) {
	vec2 i=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.0-2.0*u);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),
		mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
float swell(float x, float t) {
	float n=.5+.5*sin(x*.034+t*1.46+sin(x*.01-t*1.2));
	return 11.*sin(x*.018+t*2.35)-16.*n*n+2.*sin(x*.103-t*4.2);
}
void fragment(){
	vec2 p=UV*vec2(1280.,180.);
	float x=p.x+shift;
	float t=clock;
	float horizon=p.y-36.;
	float u=x*.58+sin(p.y*.117+t)*12.;
	float sparkle=noise(vec2(u*.093+t,p.y*.542+t*1.7));
	vec3 dark=vec3(.018,.165,.469);
	vec3 teal=vec3(.019,.679,.888);
	vec3 white=vec3(.951,.996,1.);
	vec3 col=mix(vec3(.088,.545,.938),dark,smoothstep(0.,146.,horizon));
	col=mix(col,white,smoothstep(.656,.891,sparkle)*.82);
	float alpha=smoothstep(-1.5,2.,horizon);
	for (int i=0;i<3;i++){
		if(front && i>0){break;}
		float j=front?3.0:float(i);
		float a=x*(.65+j*.17)+j*172.;
		float wave=swell(a,t+j*2.)*(.44+j*.352);
		float h=horizon-(front?119.:23.+j*44.)-wave;
		float side=noise(vec2(a*.059-t*2.1,h*.24+t));
		float spray=h+side*7.+sparkle*1.8;
		float nx=a*.012+sin(h*.18+t*.936)*.24;
		float streak=noise(vec2(nx+t*.84,h*.123-t*1.83));
		// Flat cobalt troughs and hard slivers of reflected sky follow each crest.
		float shade=clamp(streak*.5+.51-h*.014,0.,1.);
		vec3 face=mix(dark,teal,shade);
		face=mix(face,vec3(.017,.373,.77),smoothstep(.42,.52,shade)*.21);
		face=mix(face,vec3(.081,.886,.964),smoothstep(.69,.75,shade)*.44);
		face=mix(face,white,smoothstep(.79,.951,streak)*.694);
		float grain=noise(vec2(a*.29,h*.52));
		float curl=1.-smoothstep(3.,16.+streak*9.,spray);
		float edge=1.-smoothstep(0.,1.4,spray-1.6-side*2.7-streak*1.2);
		face=mix(face,white,max(edge,curl*smoothstep(.581,.741,side+grain*.27)*.94));
		float rough=smoothstep(.744,.824,side+grain*.38)*curl*.891;
		face=mix(face,white,rough);
		face=mix(face,white,smoothstep(.731,.826,sparkle)*.87);
		float layer=smoothstep(.0,1.3,spray+grain*5.7);
		if(front){
			float speck=smoothstep(.65,.86,grain)*smoothstep(-17.,-3.,spray);
			col=mix(white,face,layer);
			alpha=max(layer,speck);
		} else {
			col=mix(col,face,layer*(.615+.186*j));
		}
	}
	COLOR=vec4(col,alpha);
}
