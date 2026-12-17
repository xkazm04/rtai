shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;
uniform float beat;
instance uniform float phase = 0.;
instance uniform float vapor = 0.;

// Mouths swivel, but the columns of hot smoke always rise. Stable local
// offsets keep every plume's current independent of the animated head.
void vertex(){
	vec3 p = MODEL_MATRIX[3].xyz;
	float h = 1.-UV.y;
	float t = beat+phase;
	float sway = smoothstep(.015,.684,h);
	float curve = sin(8.7*h-1.6*t)*.161+sin(11.9*h-t*1.217)*.143;
	float width = mix(1.81,2.38,vapor);
	p.x += sway*curve;
	p.z += sway*.174*cos(h*13.9-t*1.644);
	p.y += h*mix(2.184,2.907,vapor)+.016;
	p += INV_VIEW_MATRIX[0].xyz * ((UV.x-.5)*width);
	VERTEX = (VIEW_MATRIX*vec4(p,1.)).xyz;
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
	vec2 p=vec2(7.21*UV.x+phase,5.1*h-t*.953);
	vec2 v=vec2(field(p*.86+2.6), field(p*1.39-1.4));
	vec2 curl=p+v*1.397;
	float dense=field(curl*1.465)+.34*field(curl*3.394)+.095*field(curl*6.01);
	float x=UV.x-.5+sin(h*15.3-t*2.412)*.047*smoothstep(.02,.56,h);
	float width=.019+.244*h+vapor*.024;
	float d=(x+width*(dense-.57)*.86)/width;
	float lift=.795+.205*sin(t*2.381-12.14*h);
	float ring=sin(h*19.173-t*2.743+v.x*4.);
	float body=exp(-d*d*1.61);
	float strand=exp(-abs(d-.54*ring)*4.91);
	float veil=exp(-abs(d)*1.047);
	float glint=smoothstep(.21,.984,dense)*(.573+.427*strand);
	vec3 violet=vec3(.317,.026,.55);
	vec3 lilac=vec3(1.677,.598,1.874);
	ALBEDO=mix(violet,lilac,glint);
	float fade=smoothstep(0.,.046,h)*(1.-smoothstep(.42,.979,h));
	float edge=1.-smoothstep(.368,.497,abs(x));
	ALPHA=clamp(veil*.223+strand*.337+body*(.253+glint*.381),0.,.894)*edge*fade*lift;
}
