shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){
	ALBEDO=COLOR.rgb;
	float density = COLOR.a;
	if (COLOR.r > .57 && COLOR.g < .04 && COLOR.a > .22 && COLOR.a < .46) {
		float key = abs(fract((FRAGCOORD.x + FRAGCOORD.y * .773) * .089) - .5);
		density = mix(.108, .784, 1. - smoothstep(.052, .111, key)) + .61 * (density - .22);
	}
	ALPHA = density;
}
