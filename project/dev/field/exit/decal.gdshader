shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform bool ink;
uniform sampler2D road : repeat_enable, filter_linear_mipmap;
varying vec3 world;
varying vec3 effect;
void vertex() {
	effect = INSTANCE_CUSTOM.xyz;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float spray(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p);
	float mask = 1.-smoothstep(.31,.96,r);
	vec3 tint = vec3(.005,.001,.009);
	if(effect.x > .5){
		vec3 grit = texture(road,world.xz*.461).rgb;
		float wobble = fract(dot(MODEL_MATRIX[3].xz, vec2(.147,.843)));
		p.x+=.172*p.y*(wobble-.5)+.086*(grit.r-.236);
		float a = atan(p.y,p.x)+wobble*6.28;
		float edge = .368 + .123*sin(a*8.) + .132*cos(a*5.) + .051*sin(a*27.);
		edge += .144 * smoothstep(.926,.995,sin(a*17.));
		p.x += .093 * sin(p.y*8.);
		r = length(p);
		vec2 cells = p*vec2(17.,29.)+grit.rg*.147;
		float fleck = spray(floor(cells));
		float spray_radius = smoothstep(.846,.993,fleck)*.384;
		float drip = 1.-smoothstep(spray_radius,spray_radius+.03,length(fract(cells)-.5));
		mask = max(1.-smoothstep(edge-.025,edge+.028,r),drip*step(r,.812));
		float fringe = smoothstep(.17,.584,r);
		float coarse = smoothstep(.192,.422,grit.g);
		float thin = max(.0,.362-grit.r);
		float glint = smoothstep(.47,.739,grit.r);
		vec3 pool = ink ? vec3(.031,.01,.071):vec3(.249,.002,.013);
		vec3 halo = ink ? vec3(.107,.023,.174):vec3(.744,.003,.021);
		tint = mix(pool,halo,clamp(fringe+.216*coarse,.0,1.));
		tint += vec3(.638,.232,.191)*glint;
		mask *= .914-.523*thin;
	}
	ALBEDO = tint;
	ALPHA = mask * effect.y;
}
