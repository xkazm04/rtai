shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform sampler2D flame : filter_linear_mipmap,repeat_enable;
uniform float time;
uniform float drive;
uniform float boost;
instance uniform float side = 1.;
varying vec3 local;
void vertex() {
	float t = VERTEX.z;
	float phase = time*28.+side*2.7;
	vec2 sway = vec2(cos(t*7.-phase),sin(t*5.7-phase));
	float turbulence = .63+.38*sin(phase*1.72+t*13.4);
	float radius = (.084+boost*.017)*(1.-.86*pow(t,1.27));
	VERTEX.xy *= radius*(1.+t*turbulence*.35);
	VERTEX.xy += t*t*vec2(.042,.067)*sway;
	VERTEX.y += t*t*.041;
	VERTEX.z = (.059+drive*.492+boost*1.042)*t*(.94+.132*sin(phase));
	local = vec3(UV.x,t,VERTEX.z);
}
void fragment() {
	vec2 uv = vec2(local.x+.227*side, local.y*.49-time*1.71);
	float grain = texture(flame,uv*vec2(.81,.476)).r;
	float edge = 1.-smoothstep(.259,.87,local.y-.57*(grain-.31));
	float hot = (1.-smoothstep(.031,.431,local.y))*smoothstep(.083,.42,grain);
	vec3 smoke = mix(vec3(1.,.092,.013),vec3(1.,.478,.094),hot);
	vec3 blue = mix(vec3(.071,.187,1.),vec3(.273,.848,1.),hot);
	vec3 heat = mix(smoke,blue,boost*(1.-smoothstep(.0,.45,local.y)));
	ALBEDO = heat*(1.63+hot*2.11+boost*.51);
	ALPHA = (.178+.49*edge)*edge*(.47+drive*.27+.26*boost);
}
