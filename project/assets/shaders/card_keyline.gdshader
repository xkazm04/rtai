shader_type canvas_item;
// n39 gfx round 4 (core/render/card_keyline.gd): a one-screen-pixel paper keyline round a whole-figure actor card
// (Rivet's figure, the street foes, the new machines). The owner halved the cut rigs' cream sticker rim on 2026-11-03;
// this is the thin version he approved to try: a transparent texel whose neighbours one screen pixel away are inside
// the figure prints paper, so a dark body on the dark road keeps an edge. fwidth(UV) is one screen pixel in UV
// whatever the card's scale or the zoom. The drawing itself and the vertex colour (modulate) pass through.

uniform vec4 paper : source_color = vec4(0.949, 0.910, 0.835, 1.0);  // palette.json `paper`
uniform float width_px = 1.0;  // the keyline's width in screen pixels
uniform float strength = 0.9;  // the keyline's opacity at a solid neighbour

varying vec4 modulate;  // the vertex colour alone: in fragment() COLOR already carries the texture

void vertex() {
	modulate = COLOR;
}

void fragment() {
	// Branchless: derivatives and implicit-LOD taps stay in uniform control flow.
	vec4 c = texture(TEXTURE, UV);
	vec2 d = fwidth(UV) * width_px;
	vec2 e = d * 0.7071;
	float a = max(texture(TEXTURE, UV + vec2(d.x, 0.0)).a, texture(TEXTURE, UV - vec2(d.x, 0.0)).a);
	a = max(a, max(texture(TEXTURE, UV + vec2(0.0, d.y)).a, texture(TEXTURE, UV - vec2(0.0, d.y)).a));
	a = max(a, max(texture(TEXTURE, UV + e).a, texture(TEXTURE, UV - e).a));
	a = max(a, max(texture(TEXTURE, UV + vec2(e.x, -e.y)).a, texture(TEXTURE, UV + vec2(-e.x, e.y)).a));
	// Only outside the figure (own alpha under a half) and next to it.
	float k = smoothstep(0.35, 0.65, a) * strength * (1.0 - smoothstep(0.35, 0.65, c.a));
	c.rgb = mix(c.rgb, paper.rgb, k * (1.0 - c.a));
	c.a = max(c.a, k);
	COLOR = c * modulate;
}
