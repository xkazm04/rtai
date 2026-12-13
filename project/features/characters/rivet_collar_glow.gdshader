shader_type canvas_item;
render_mode blend_add, unshaded;
// n39 rivet: Rivet's collar lights up on a parry (RivetBeatsDraw.glow). Draws only the cell's
// vermilion pixels (r well over g and b: the hazard stripes; never the rust, never the visor's
// yellow), white-hot at full strength, with a soft halo so it reads at 32 px/m. One Rivet, so
// one material: only the twin that shows sets `amount`.
uniform float amount = 0.0;    // 0..1
uniform float gate = 0.30;      // r - max(g, b) above which a pixel is collar
uniform float halo_px = 3.0;    // the halo's reach in texture px
uniform vec3 hot : source_color = vec3(1.0, 0.36, 0.10);

float collar(sampler2D tex, vec2 uv) {
	vec4 c = texture(tex, uv);
	return smoothstep(gate, gate + 0.14, c.r - max(c.g, c.b)) * c.a;
}

void fragment() {
	float core = collar(TEXTURE, UV);
	float halo = 0.0;
	for (int i = 0; i < 8; i++) {
		vec2 d = vec2(cos(float(i) * 0.785398), sin(float(i) * 0.785398)) * TEXTURE_PIXEL_SIZE;
		halo += collar(TEXTURE, UV + d * halo_px) + collar(TEXTURE, UV + d * halo_px * 2.0);
	}
	halo = clamp(halo / 6.0, 0.0, 1.0);
	float white = smoothstep(0.6, 1.0, amount);
	vec3 rgb = mix(hot, vec3(1.0, 0.92, 0.80), white * core);
	COLOR = vec4(rgb, clamp(core * 0.9 + halo * 0.55, 0.0, 1.0) * amount);
}
