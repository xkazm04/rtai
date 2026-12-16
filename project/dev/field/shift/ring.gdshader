shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float beat = .5;
void fragment() {
	float r = length(UV-.5)*2.;
	float w = max(.001,fwidth(r));
	float rim = 1.-smoothstep(.015,.016+w,abs(r-.796));
	float inner = 1.-smoothstep(.006,.007+w,abs(r-.651));
	float halo = exp(-abs(r-.794)*15.);
	ALBEDO = vec3(.1,1.,.817)*(1.+rim*.565);
	EMISSION = vec3(.4,.96,.723)*rim*(1.9+beat*.55);
	ALPHA = clamp(rim+inner*.844+halo*(.32+.17*beat),0.,1.);
}
