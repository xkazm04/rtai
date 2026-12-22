shader_type canvas_item;
// n44 seen, the rival that competes with rivet_seen.gdshader: his exact outline as an ink figure with a paper edge
// and his vermilion collar, only on the pixels where the screen does not show him (something covers him).

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform vec4 paper : source_color = vec4(0.949, 0.910, 0.835, 1.0);
uniform vec4 ink : source_color = vec4(0.090, 0.075, 0.106, 1.0);
uniform vec4 verm : source_color = vec4(0.910, 0.314, 0.165, 1.0);
uniform float body = 0.8;
uniform float edge_px = 1.5;
uniform float off_by = 0.09;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
}

float hidden(sampler2D tex, sampler2D scr, vec2 uv, vec2 at, vec3 tone) {
	vec3 d = abs(texture(tex, uv).rgb * tone - texture(scr, at).rgb);
	return smoothstep(off_by, off_by * 2.0, max(d.r, max(d.g, d.b)));
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 d = fwidth(UV) * edge_px;
	vec2 s = SCREEN_PIXEL_SIZE * edge_px;
	float in_body = step(0.5, c.a);
	float cover = 0.0;
	float rim = 0.0;
	for (int i = -1; i <= 1; i++) {
		for (int j = -1; j <= 1; j++) {
			vec2 o = vec2(float(i), float(j));
			float a = step(0.9, texture(TEXTURE, UV + o * d).a);
			float h = a * hidden(TEXTURE, screen, UV + o * d, SCREEN_UV + o * s, modulate.rgb);
			cover += h / 9.0;
			rim = max(rim, h);
		}
	}
	float on = smoothstep(0.35, 0.6, cover) * in_body;
	float red = smoothstep(0.2, 0.3, c.r - max(c.g, c.b));
	vec4 o = vec4(mix(ink.rgb, verm.rgb, red), on * body);
	float r = (1.0 - in_body) * rim;
	COLOR = mix(o, vec4(paper.rgb, 0.9), r) * vec4(1.0, 1.0, 1.0, modulate.a);
}
