shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float clock=0.;
void fragment(){
	float dist=length(VERTEX);
	vec3 c=COLOR.rgb;
	float hot=max(c.r,max(c.b,c.g));
	float blink=step(.937,c.r)*step(c.b,.097);
	float lit=smoothstep(.393,.612,hot);
	float lamp=step(.876,c.r)*step(.556,c.g);
	float pulse=.918+.209*sin(clock*1.61+VERTEX.y*.39);
	c*=mix(.39,1.753*pulse,lit);
	c*=1.-blink*.581*smoothstep(.49,.52,cos(clock*5.821));
	c+=vec3(.976,.417,.14)*lamp;
	float haze=smoothstep(66.,961.,dist);
	ALBEDO=mix(c,vec3(.047,.075,.153),haze);
}
