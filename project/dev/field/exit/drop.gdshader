shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

void fragment() {
	vec2 p = (UV-.5)*vec2(2.,2.633);
	float d = length(p);
	float angle = atan(p.y,p.x);
	float gradient = max(.01,fwidth(d));
	float outside = 1.-smoothstep(.765-gradient,.796+gradient,d);
	float band = smoothstep(.625-gradient,.636+gradient,d);
	float cut = step(.068,fract(angle*6./TAU));
	float ring = outside*band*cut;
	float halo = 1.-smoothstep(.19,1.,d);
	float shadow = 1.-smoothstep(.24,.56,d);
	vec3 orange = vec3(1.63,.663,.048);
	ALBEDO = mix(orange,vec3(.029,.031,.072),shadow);
	float far = smoothstep(13.,37.,length(VERTEX));
	float fade = 1.-smoothstep(55.,78.,length(VERTEX));
	ALPHA = fade*(.61+far*.39)*min(1.,.55*halo+.975*ring+shadow*.3);
}
