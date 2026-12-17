shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float beat;
varying float phase;
void vertex(){
	phase=MODEL_MATRIX[3].x*5.77+MODEL_MATRIX[3].z*2.39;
}
float hash(vec2 p){
	vec3 q=fract(vec3(p.xyx)*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float field(vec2 p){
	vec2 i=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
void fragment(){
	float h=1.-UV.y;
	float t=beat+phase;
	vec2 p=vec2(5.*UV.x,6.*h-t*.86);
	float swirl=field(p*1.35);
	float f=field(p+vec2(swirl,-swirl)*1.6)+.28*field(p*2.36);
	float x=UV.x-.5-(sin(12.*h-t*1.93)*.115+sin(7.*h-t)*.143)*smoothstep(.0,.67,h);
	float width=.029+.334*h;
	float d=abs(x+width*(f-.5)*.84)/width;
	float curl=field(p*vec2(2.4,1.42)+vec2(-f*1.45,swirl));
	d=abs(d+.69*(curl-.42));
	float veil=(1.-smoothstep(.18,1.,d))*(1.-smoothstep(.33,1.,h));
	float edge=smoothstep(.22,.64,f)*(1.-smoothstep(.653,.73,abs(f-.34)));
	ALBEDO=mix(vec3(.293,.019,.42),vec3(1.21,.347,1.69),edge);
	float billow=1.-smoothstep(.015,.321,abs(d-.454*curl));
	ALPHA=veil*(.17+.28*edge+.335*billow)*smoothstep(.0,.053,h);
}
