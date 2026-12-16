shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float layer=0.;
varying vec3 local;

float dust(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.113,.097,.106));
	v+=dot(v,v.zxy+31.75);
	return fract((v.x+v.z)*v.y);
}
float grain(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(dust(i),dust(i+vec2(1.,0.)),f.x),mix(dust(i+vec2(0.,1.)),dust(i+vec2(1.)),f.x),f.y);
}
float line(float d,float width,float aa){
	return 1.-smoothstep(width-aa,width+aa,abs(d));
}
float slit(vec2 p,float width,float aa){
	return (1.-smoothstep(.257,.296,abs(p.x)))*line(fract(p.y*6.6)-.5,width,aa*6.6);
}

void vertex(){
	local=VERTEX;
}
void fragment(){
	vec2 p=local.xz;
	vec2 plane=p+vec2(.73,.15);
	float aa=max(.003,.39*length(fwidth(p)));
	vec2 floor_id=floor(plane*.5);
	vec2 cell=abs(fract(plane*.5)-.5)*2.;
	float warm=dust(floor_id)+grain(p*.53)*.39;
	float grime=grain(p*5.)*.26+grain(p*13.)*.31+grain(p*27.)*.43;
	float mask=grain(p*vec2(2.1,3.8))+grain(p*vec2(6.6,4.2))*.45;
	float stains=smoothstep(.767,1.116,mask+grime*.213);
	vec3 base=mix(vec3(.442,.426,.546),vec3(.663,.638,.748),warm*.697)*(grime*.19+.925);
	base*=1.-stains*.117;
	base+=vec3(.051,.048,.036)*smoothstep(.764,.913,grime);
	float rubber=line(fract(p.x*.101+p.y*.02)-.5,.117,aa*.12);
	base*=1.-rubber*.077*stains;
	float gap=max(cell.x,cell.y);
	base*=1.-line(1.-gap,.008,aa)*.73;
	base+=vec3(.097)*line(.977-cell.x,.014,aa)*(1.-gap*.48);
	float stud=length(cell-vec2(.872));
	base*=1.-.7*line(stud,.027,aa);
	base*=1.-.32*line(stud-.047,.005,aa);
	float rail=min(abs(p.x+9.319),abs(p.x-12.949));
	float slash=line(fract((p.y+.762*p.x)*.867)-.5,.272,aa);
	float yellow=line(rail,.245,aa)*slash;
	yellow=max(yellow,line(p.y-7.502,.334,aa)*line(p.x-1.719,4.218,aa)*slash);
	yellow=max(yellow,line(p.x+2.409,.09,aa)*line(p.y-8.721,1.301,aa));
	yellow=max(yellow,line(p.y+10.162,.172,aa)*line(p.x-9.763,2.24,aa)*slash);
	if (layer>.5) {
		yellow=max(yellow,line(fract(p.y*.558)-.5,.229,aa)*line(p.x+7.82,.122,aa));
		yellow=max(yellow,line(p.y-3.142,.067,aa)*line(p.x,8.,aa));
	}
	yellow=max(yellow,line(p.y-8.527,.444,aa)*line(p.x-9.886,.789,aa)*slash);
	yellow*=smoothstep(.241,.449,grime);
	base=mix(base,vec3(.978,.566,.058),yellow);
	vec2 trench=vec2(p.x-11.54,p.y);
	float inside=line(p.y+.91,9.362,aa);
	float grill=line(trench.x,.356,aa)*inside;
	float slot=slit(trench,.298,aa)*inside;
	vec2 across=vec2(p.y-9.066,p.x);
	grill=max(grill,line(across.x,.305,aa));
	slot=max(slot,slit(across,.27,aa));
	base=mix(base,vec3(.114,.129,.232),grill);
	base=mix(base,vec3(.011,.013,.047),slot);
	vec2 amber=vec2(9.92,-10.841);
	if(layer>.5) amber=vec2(2.29,-11.39);
	float spill=layer<1.5 ? 1.-smoothstep(.2,2.77,length((p-amber)*vec2(.857,1.52))) : 0.;
	vec3 warmglow=vec3(.766,.184,.023)*spill*spill;
	float side=layer<.5 ? 1.-smoothstep(.35,2.541,length((p-vec2(3.2,-13.364))*vec2(.72,1.01))) : 0.;
	float top=smoothstep(-.109,.0,local.y);
	ALBEDO=base;
	EMISSION=warmglow+vec3(.008,.342,.576)*side*side+base*vec3(.083,.137,.318)*top+vec3(.007,.009,.031);
}

void light(){
	float nl=dot(NORMAL,LIGHT);
	float value=.19+.782*smoothstep(.15,.55,nl);
	DIFFUSE_LIGHT+=value*vec3(1.,.906,.791)*ATTENUATION;
}
