shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform float surge=0.;
uniform float clock=0.;
uniform float bank=0.;
uniform float damage=0.;
uniform bool calm=false;

float hash(vec2 p){
	vec3 r=fract(p.xyx*vec3(.147,.112,.156));
	r+=dot(r,r.zxy+31.71);
	return fract((r.x+r.z)*r.y);
}

float rain(vec2 uv,float scale,float speed) {
	uv.x+=(.114+bank*.081)*uv.y;
	vec2 p=uv*vec2(424.,9.2)*scale;
	p.y-=clock*speed;
	vec2 cell=floor(p);
	float h=hash(cell);
	float x=abs(fract(p.x)-(.28+h*.44));
	float y=abs(fract(p.y)-.5);
	return smoothstep(.5,.93,h)*(1.-smoothstep(.01,.263,x))*(1.-smoothstep(.0,.47-h*.309,y));
}

void fragment() {
	vec2 uv=SCREEN_UV;
	vec2 delta=uv-vec2(.5,.443);
	float v=dot(delta,delta);
	float edge=smoothstep(.044,.336,v);
	vec2 streak=delta*edge*(.009+surge*.019);
	if(calm)streak=vec2(0.);
	vec3 c=texture(scene,uv).rgb*.46;
	c+=texture(scene,uv-streak*.361).rgb*.25;
	c+=texture(scene,uv-streak*.701).rgb*.174;
	c+=texture(scene,uv-streak).rgb*.116;
	float water=rain(uv,.77,17.)+.555*rain(uv,1.64,29.);
	float glow=exp(-mod(clock+.126,7.194)*9.);
	c+=vec3(.469,.62,.931)*water*(.177+v*.329)*(calm?.22:1.);
	c+=vec3(.263,.461,.79)*glow*(1.-uv.y)*(calm?0.:.376);
	c*=.983-.243*edge;
	c+=vec3(.807,.052,.045)*damage*(edge+.28)*(calm?.23:.77);
	c+=(hash(floor(uv/SCREEN_PIXEL_SIZE)+floor(clock*26.))-.5)*.021;
	COLOR=vec4(c,1.);
}
