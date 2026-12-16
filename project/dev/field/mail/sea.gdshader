shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float clock=0.;
varying vec3 world;
varying float fog;
float hash(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.3123,.2149,.4193));
	v+=dot(v,v.yzx+21.48);
	return fract((v.x+v.z)*v.y);
}
float tide(vec2 p) {
	vec2 cell=floor(p);
	vec2 blend=fract(p);
	blend=blend*blend*(3.-2.*blend);
	return mix(mix(hash(cell),hash(cell+vec2(1.,0.)),blend.x),mix(hash(cell+vec2(0.,1.)),hash(cell+1.),blend.x),blend.y);
}
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 uv=world.xz*vec2(.4,.645);
	float shoal=tide(uv*.047+clock*.022);
	float wake=tide(uv*.17-vec2(clock*.013,.0));
	float swell=tide(uv*.61+wake+.144*clock);
	float rip=tide(uv*1.34+.428*swell-clock*.243);
	float light=.61*rip+.39*swell;
	vec3 color=mix(vec3(.002,.064,.295),vec3(.002,.318,.506),shoal);
	color=mix(color,vec3(.003,.628,.779),smoothstep(.61,.95,wake)*.84);
	vec3 sight=normalize(world-CAMERA_POSITION_WORLD);
	float gleam=smoothstep(.39,.687,sight.x)*(1.-smoothstep(.69,.97,sight.x));
	float sparkle=smoothstep(.79-.14*gleam,.876-.14*gleam,light);
	float ripple=(1.-smoothstep(.015,.033,abs(.5-swell)))*smoothstep(.6,.81,rip);
	fog=smoothstep(155.,710.,length(VERTEX));
	float fade=1.-smoothstep(210.,430.,length(VERTEX));
	color+=rip*vec3(.003,.04,.055)+vec3(1.,1.21,1.5)*(sparkle*(.53+gleam)+ripple*.34)*fade;
	ALBEDO=color;
	EMISSION=mix(color*.612,vec3(.241,.55,.894),fog);
}
void light(){
	DIFFUSE_LIGHT += vec3(.375)*ATTENUATION*(1.-fog);
}
