shader_type canvas_item;
#define UP_KEYLINE
#include "crowd_atlas_vertex.gdshaderinc"
// n45: the upright far crowd with the near cards' paper keyline (assets/shaders/card_keyline.gdshader:
// the same taps, width and strength), so nobody gains an edge as he comes near. One screen pixel at
// any zoom, so it is drawn here and not baked. The fallen keep what their near cards were baked with.

uniform vec4 paper : source_color = vec4(0.949, 0.910, 0.835, 1.0);
uniform float width_px = 1.0;
uniform float strength = 0.9;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 d = fwidth(UV) * width_px;
	vec2 e = d * 0.7071;
	float a = max(texture(TEXTURE, UV + vec2(d.x, 0.0)).a, texture(TEXTURE, UV - vec2(d.x, 0.0)).a);
	a = max(a, max(texture(TEXTURE, UV + vec2(0.0, d.y)).a, texture(TEXTURE, UV - vec2(0.0, d.y)).a));
	a = max(a, max(texture(TEXTURE, UV + e).a, texture(TEXTURE, UV - e).a));
	a = max(a, max(texture(TEXTURE, UV + vec2(e.x, -e.y)).a, texture(TEXTURE, UV + vec2(-e.x, e.y)).a));
	float stands = step(UV.y * up_size.y, up_fall_row);
	float k = smoothstep(0.35, 0.65, a) * strength * (1.0 - smoothstep(0.35, 0.65, c.a)) * stands;
	c.rgb = mix(c.rgb, paper.rgb, k * (1.0 - c.a));
	c.a = max(c.a, k);
	COLOR = c * up_modulate;
}
