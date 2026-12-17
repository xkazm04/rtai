shader_type spatial;
render_mode unshaded, cull_front, fog_disabled;
uniform sampler2D pane : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float beat;
void fragment(){
	vec2 p=vec2(UV.x*3.,UV.y*.963+.031);
	vec3 rgb=texture(pane,p).rgb;
	float light=smoothstep(.35,.76,rgb.r);
	float f=.96+.04*sin(beat*2.7+UV.x*100.);
	float fade=smoothstep(.04,.51,UV.y);
	ALBEDO=vec3(.014,.006,.029)+(rgb*.219+rgb*light*f*.183)*fade;
}
