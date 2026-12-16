shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float speed = 1.;

// Widen the highlights into travelling arcs to keep twelve fast blades from strobing.
void fragment() {
	vec2 p = (UV-.5)*2.07;
	float r = length(p);
	float a = atan(p.y,p.x);
	float m = smoothstep(.33,.39,r)*(1.-smoothstep(.93,.99,r));
	float glints = pow(.5+.5*cos(a*3.+r*.59),4.);
	float arc = smoothstep(.59,.62,r)*(1.-smoothstep(.62,.67,r));
	vec3 hue = mix(vec3(.032,.023,.04),vec3(.68,.45,.28),glints*.77);
	ALBEDO = hue*(.69+r*.49)+vec3(.22,.15,.13)*arc*glints;
	ALPHA = m*speed*(.7+.3*glints);
}
