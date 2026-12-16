shader_type canvas_item;
render_mode unshaded;

// The near port is a moving layer. Shift it toward sky blue with depth so
// crossing a bright cloud never erases a crane or competes with the hero.
void fragment() {
	vec4 paint=texture(TEXTURE,UV);
	float y=smoothstep(.32,.85,SCREEN_UV.y);
	vec3 indigo=mix(vec3(.085,.322,.665),vec3(.143,.425,.739),y);
	vec3 sky=mix(vec3(.35,.68,.99),vec3(.64,.83,1.),y);
	float luma=dot(paint.rgb,vec3(.21,.72,.07));
	vec3 shade=mix(indigo,sky,luma);
	shade=mix(shade,paint.rgb,.23);
	shade=mix(shade,sky,.132+.24*y);
	COLOR=vec4(shade,smoothstep(.04,.93,paint.a)*.904);
}
