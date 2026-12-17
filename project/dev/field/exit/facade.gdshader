shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D masonry : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float time;
instance uniform float panel = 0.;
void fragment() {
	vec2 uv = vec2((floor(panel)+.012+.976*UV.x)*.25, UV.y);
	vec3 paint = texture(masonry,uv).rgb;
	float depth = length(VERTEX);
	float beam = smoothstep(.59,.98,sin(UV.x*2.+time*1.29+panel*2.)*cos(UV.y*2.7));
	float bulb = smoothstep(.22,.85,paint.g);
	vec3 lit = paint*(.384 + .75*bulb + .19*sin(time*3.+floor(panel)));
	lit += bulb*.241*vec3(1.,.51,.173);
	lit += beam*paint*vec3(.72,.15,.57);
	lit += vec3(.104,.012,.042)*smoothstep(.76,1.,UV.y);
	ALBEDO = mix(lit,vec3(.117,.026,.067),smoothstep(32.,145.,depth));
}
