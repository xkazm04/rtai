shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float clock=0.;
uniform vec2 focus=vec2(-1.);

float hash(vec2 p) {
	vec3 z=fract(p.xyx*vec3(.1031,.11369,.13787));
	z+=dot(z,z.yzx+19.19);
	return fract((z.x+z.y)*z.z);
}
float noise(vec2 p) {
	vec2 cell=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(cell),hash(cell+vec2(1.,0.)),f.x),
	           mix(hash(cell+vec2(0.,1.)),hash(cell+1.),f.x),f.y);
}
void fragment() {
	vec2 p=UV*2.-1.;
	float d=length(p);
	vec2 drift=vec2(COLOR.g*9.18-clock*.925,clock*2.48);
	float wind=noise(p*2.9+drift)*.517+noise(p*6.37-drift)*.308+noise(p*17.9)*.175;
	float v = COLOR.b * 81.31;
	float filament = noise(p*15.3 + drift + v)*.382 + .284*noise(p*26. + clock*.69);
	float explosion = smoothstep(.07,.1,COLOR.b);
	wind += (filament - .333)*.714*explosion;
	float fuel = (.573+1.106*wind)*COLOR.r*(1.-d*.422);
	float hot=smoothstep(.81,1.17,fuel);
	float edge=smoothstep(.516,.972,d+.531*(.437-wind));
	edge=max(edge,smoothstep(.816,1.,d));
	vec3 soot=mix(vec3(.006,.009,.021),vec3(.116,.096,.127),wind);
	soot += vec3(.141,.063,.029) * wind * explosion;
	vec3 flame=mix(vec3(1.673,.094,.012),vec3(3.2,1.529,.176),hot);
	flame += vec3(.83,.642,.127)*smoothstep(.497,.611,filament);
	ALBEDO=mix(soot,flame,smoothstep(.792,1.179,fuel));
	// Thin billowing smoke where the next interceptor crosses the wreck.
	vec2 sight = (SCREEN_UV-focus) * vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.);
	float clearance = .611*exp(-dot(sight,sight)*385.);
	ALPHA=(1.-edge)*COLOR.a*(1.-clearance);
}
