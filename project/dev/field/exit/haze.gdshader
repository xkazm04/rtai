shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;
instance uniform vec4 spill : source_color = vec4(1.,.51,.1,.56);
instance uniform float halo_size = 1.;
void vertex() {
	vec3 origin = (MODELVIEW_MATRIX * vec4(0.,0.,0.,1.)).xyz;
	float distance = max(1.,abs(origin.z));
	origin.z += min(distance*.16,.67);
	vec2 uv = VERTEX.xy*halo_size;
	POSITION = PROJECTION_MATRIX*vec4(origin + vec3(uv,0.),1.);
}
void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p);
	float halo = pow(max(.0,1.-r),3.49);
	float fringe = exp(-24.*abs(p.y)-5.*abs(p.x));
	float intensity = halo + .12*fringe;
	ALBEDO = spill.rgb;
	ALPHA = clamp(intensity * spill.a, .0, 1.);
}
