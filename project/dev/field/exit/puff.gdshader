shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
instance uniform float age = 0.;
instance uniform float index = 0.;

void fragment() {
	vec2 p = UV*2.-1.;
	float d = length(p);
	float a = atan(p.y,p.x);
	float edge = .794 + .075*sin(a*5.+index) + .043*sin(a*8.-index);
	edge += .036*sin(a*12.+index+age*2.);
	float scallop = 1.-smoothstep(edge-.025,edge+.014,d);
	float core = length(p+vec2(.163,.19)) + .07*cos(a*5.+index);
	float glint = smoothstep(.592,.63,core) * (1.-smoothstep(.62,.67,core));
	float shade = smoothstep(.614,.641,core);
	vec3 cream = vec3(.342,.147,.219);
	vec3 dusk = vec3(.213,.103,.188);
	ALBEDO = mix(cream,dusk,.06+shade*.773) + glint*.139;
	ALPHA = scallop*(1.-smoothstep(.55,1.,age))*.621;
}
