shader_type sky;
uniform sampler2D blue : source_color, filter_linear, repeat_disable;

void sky() {
	float longitude=atan(EYEDIR.x,-EYEDIR.z);
	float latitude=asin(clamp(EYEDIR.y,-1.,1.));
	float u=fract(longitude*.504+.083);
	float v=.848-latitude*1.63;
	float warp=sin(u*TAU)*.024*(1.-v);
	vec3 day=texture(blue,vec2(.09+.91*u,v+warp)).rgb;
	float next=(u-.915)*.91+.013;
	vec3 boundary=texture(blue,vec2(next,v+warp)).rgb;
	day=mix(day,boundary,smoothstep(.915,1.,u));
	day=mix(vec3(.006,.036,.438),day,smoothstep(-.012,.035,v));
	day=mix(day,vec3(.317,.602,.93),smoothstep(.939,1.053,v));
	vec2 delta=vec2(longitude-.711,latitude-.553);
	float ray=atan(delta.y,delta.x);
	float blade=pow(abs(cos(ray*9.+sin(ray*15.))),5.);
	float dist=length(delta);
	day+=vec3(.93,.897,.794)*(.198+blade*.157)*exp(-dist*8.6);
	day+=vec3(.41,.64,1.)*pow(max(0.,1.-dist*3.),5.);
	day+=vec3(3.)*pow(max(0.,1.-dist*12.),3.);
	COLOR=day*vec3(1.,.945,1.04);
}
