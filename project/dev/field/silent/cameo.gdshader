shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float value = dot(tex.rgb, vec3(.32, .594, .086));
	float dark = smoothstep(.16, .327, value);
	float scratch = smoothstep(.155,.249,abs(fract((FRAGCOORD.x + FRAGCOORD.y * .564) * .252) - .5));
	float white = smoothstep(.39, .648, value);
	vec3 paper = vec3(.994, .963, .888);
	vec3 ink = vec3(.022, .025, .04);
	float tone = mix(dark * (.522 + .443 * scratch), .994, white);
	vec3 paint = mix(ink, paper, tone);
	float neck = smoothstep(.381, .58, tex.r - tex.b) * smoothstep(.478, .618, UV.y);
	paint = mix(paint, vec3(.951, .034, .075) * (.54 + .46 * scratch), neck);
	COLOR = vec4(paint, tex.a);
}
