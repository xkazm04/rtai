shader_type canvas_item;
// The acid look's one full-screen pass (weekend lab, --acid-look=on; AcidLook): it replaces the D4 print and the
// D5 overlay over the world canvas, under the actors. The art brings its own ink and colour; this pass brings the
// LIGHT: one tinted key pool on the deck, cut into three hard bands with pen strokes at each step (as light_ink),
// every band below the key sinking from acid green into plum, the pair's other half. Positions are metres on the
// ground, so the bands lie on the floor and squash with the camera's tilt.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform sampler2D grime_tex : filter_linear, repeat_enable;
uniform vec2 world_px = vec2(0.0);    // the camera's world offset in screen px (0 = the world's origin)
uniform vec2 m_per_px = vec2(0.02);   // metres of ground per screen px
uniform vec4 deck = vec4(-22.0, -22.0, 44.0, 44.0);  // the lit floor (m): x, y, w, h
uniform vec4 pools[2];                // the floodlights' patches (m): centre, half axes
uniform float turns[2];               // each patch's turn on the ground (radians)
// per band (key, mid, shade): the hue the art leans to, by how much, and how bright the band prints
uniform vec3 key_hue : source_color = vec3(0.7, 0.9, 0.3);
uniform vec3 mid_hue : source_color = vec3(0.3, 0.6, 0.4);
uniform vec3 shade_hue : source_color = vec3(0.4, 0.15, 0.45);
uniform vec3 lean = vec3(0.5, 0.2, 0.75);
uniform vec3 level = vec3(1.1, 0.8, 0.6);
uniform float spill_m = 5.0;           // how far the mid band reaches past a bar
uniform float stain = 0.14;           // the old wet patches: one flat step darker
uniform float hatch_m = 0.16;         // the pen strokes' period on the ground

const vec3 LUMA = vec3(0.299, 0.587, 0.114);
// a floodlight's bar: metres inside its straight edge (negative outside)
float bar(vec2 m, vec4 pool, float turn) {
	vec2 d = m - pool.xy;
	float c = cos(turn), s = sin(turn);
	d = pool.zw - abs(vec2(c * d.x + s * d.y, c * d.y - s * d.x));
	return min(d.x, d.y);
}

vec3 lit_as(vec3 src, float l, vec3 hue, float k, float lev) {
	return mix(src, hue * l / max(dot(hue, LUMA), 0.05), k) * lev;
}

void fragment() {
	vec2 m = (FRAGCOORD.xy + world_px) * m_per_px;
	vec3 src = texture(screen_tex, SCREEN_UV).rgb;
	vec2 in_deck = step(deck.xy, m) * step(m, deck.xy + deck.zw);
	float on_deck = in_deck.x * in_deck.y;
	float at = max(bar(m, pools[0], turns[0]), bar(m, pools[1], turns[1]));
	// 2 = key, 1 = the mid band spill_m around it, 0 = shade; pen strokes close each step
	float stroke = abs(fract((m.x - m.y) / hatch_m) - 0.5) * 2.0;
	float band = step(0.0, at + stroke * 0.35) + step(-spill_m, at + stroke * 0.6);
	float l = dot(src, LUMA);
	vec3 col = band > 1.5 ? lit_as(src, l, key_hue, lean.x, level.x)
		: (band > 0.5 ? lit_as(src, l, mid_hue, lean.y, level.y) : lit_as(src, l, shade_hue, lean.z, level.z));
	col *= 1.0 - stain * step(0.60, texture(grime_tex, m * 0.0135 + 0.31).r);
	COLOR = vec4(mix(src, min(col, vec3(1.0)), on_deck), 1.0);
}
