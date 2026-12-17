shader_type spatial;
render_mode unshaded;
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
void fragment(){
	vec2 p=world.xz*vec2(.91,4.);
	float a=noise(p+vec2(beat*.27,beat*.68))+.34*noise(p*2.7-vec2(beat,-beat*.38));
	float b=noise(p*.51*.77+vec2(beat*.32,-beat*.4));
	float wave=a*.55+b*.45;
	float glint=smoothstep(.74,.87,wave);
	vec3 dir=normalize(world-CAMERA_POSITION_WORLD);
	float u=atan(dir.x,dir.z)/6.283185*5.+.14*(wave-.45);
	vec3 mirrored=texture(pane,vec2(u,.73+dir.y*.23+(a-.6)*.626)).rgb;
	float bank=noise(world.xz*.19);
	vec3 base=mix(vec3(.006,.026,.057),vec3(.018,.285,.226),bank*wave*1.56);
	float streak=pow(max(0.,sin(world.x*.986+wave*1.33)),8.);
	vec3 source=mix(vec3(.05,.927,.769),vec3(1.,.471,.118),streak);
	ALBEDO=base+mirrored*.77+glint*source*.362+source*step(.896,wave);
}
