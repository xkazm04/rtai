shader_type sky;
uniform sampler2D clouds : source_color, filter_linear, repeat_disable;
void sky(){
	float u=clamp(.885+atan(EYEDIR.x,-EYEDIR.z)*.937,.017,.988);
	float v=.928-(asin(clamp(EYEDIR.y,-1.,1.))+.234)*4.37;
	vec3 c=texture(clouds,vec2(u,clamp(v,.0,1.))).rgb;
	c=mix(c,vec3(.028,.14,.701),1.-smoothstep(-.021,.17,v));
	COLOR=mix(c*vec3(1.09,.992,1.035),vec3(.316,.616,.971),smoothstep(.886,1.11,v));
}
