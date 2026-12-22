shader_type canvas_item;
// The time-of-day grade (data/tables/lights.json `grades`, core/render/light_layer.gd): a full-screen rect on the
// `light` canvas under the additive lights. It reads the printed screen and re-prints it at a lower ink level:
//  - luminance l -> paper_level * l^gamma (hue kept: the paper stays warm cream-grey, the charcoal streets sink
//    toward the ink, the ink stays ink), so night is the same black-and-white print, darker and harder
//  - a pixel the palette gates call an accent (vermilion / teal / cop blue; blood passes the vermilion gate) keeps up to `accent_keep` of its own value:
//    at night the spot colours (threats, cops, danger cues, souls) stand out of the darkened print
//  - `age` (the page age, LookOverlay.page_age: the D5 overlay's aged paper, routed here so the actors age WITH
//    the world they stand on): the neutral print warms toward the mock's sepia first; accents keep their hue
// The `day` grade with age 0 hides the rect (zero cost). Uniforms are grade-row data except the gates (palette.json)
// and the age (look_d5.params.json `world.age` x the overlay amount; the gains: page_age.gdshaderinc).

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float paper_level = 1.0;  // luminance the paper (l = 1) prints at
uniform float gamma = 1.0;        // > 1 sinks the mids and darks faster than the paper
uniform float warmth = 0.0;       // n43 light: -1..1, the print leans cool or warm; accents and lit ground keep their own hue
uniform float accent_keep = 0.0;  // 0..1: how much of an accent pixel escapes the grade
uniform float verm_gate = 0.31;   // palette.json gates (PaletteTokens.classify)
uniform float teal_gate = 0.26;
uniform float blue_gate = 0.08;
#include "res://assets/shaders/page_age.gdshaderinc"
// n39 gfx round 2 (--look-n39): inside a light printed on the ground (ground_light.gdshaderinc, the rows and the
// world lock StreetWear writes here too) the grade lifts by `light_relief`: a lamp pool is the day page showing
// through the dusk, on the pavement and on the bodies standing in it, which keep their full ink. light_n 0 = as before.
#include "res://assets/shaders/ground_light.gdshaderinc"
uniform vec2 inv_x = vec2(1.0, 0.0);
uniform vec2 inv_y = vec2(0.0, 1.0);
uniform vec2 world_px = vec2(0.0);
uniform float light_relief = 0.85;
// n43 light: the two fighters of a boss room (foot x m, foot y m, half-width m, height m up the page). A tall body
// stands out of the pool at its feet, so its upper half sank with the unlit floor behind it: the grade lifts over it.
uniform int figure_n = 0;
uniform vec4 figures[2];
const float FIGURE_EDGE = 1.2;  // the hatched fringe round a figure, m

float figure_keep(vec2 m, float hatch) {
	float k = 0.0;
	for (int i = 0; i < figure_n; i++) {
		vec4 a = figures[i];
		vec2 d = m - a.xy;
		d.y += clamp(-d.y, 0.0, a.w);
		k = max(k, 1.0 - smoothstep(a.z, a.z + FIGURE_EDGE, length(d)));
	}
	return k <= 0.0 ? 0.0 : (k >= 1.0 ? 1.0 : step(hatch, k * 0.98));
}

// The street's own print (neutral, mid grey): the lift is for the bodies, so no pale column stands on the floor.
float floor_like(vec3 c, float l) {
	float chroma = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
	return (1.0 - smoothstep(0.05, 0.12, chroma)) * smoothstep(0.12, 0.22, l) * (1.0 - smoothstep(0.7, 0.85, l));
}

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	c = page_age(c);
	float l = max(dot(c, vec3(0.299, 0.587, 0.114)), 1e-4);
	float f = paper_level * pow(l, gamma - 1.0);
	float verm = (c.r - max(c.g, c.b)) / verm_gate;
	float teal = (min(c.g, c.b) - c.r) / teal_gate;
	float blue = (c.b - max(c.r, c.g)) / blue_gate;
	float accent = smoothstep(0.6, 1.0, max(max(verm, teal), blue));
	f = mix(f, 1.0, accent * accent_keep);
	float lean = warmth * (1.0 - accent);
	if (light_n > 0) {
		vec2 fw = FRAGCOORD.xy + world_px;
		vec2 m = (inv_x * fw.x + inv_y * fw.y) / 32.0;
		float hatch = light_hatch(fw);
		float cover = light_cover(m, hatch);
		float road = streak_on > 0.0 ? 1.0 - smoothstep(0.3, 0.5, l) : 0.0;
		if (road > 0.0) {
			// n40: on the soaked road (the dark print) a pool mirrors less and its streak keeps paper
			cover = max(cover * (1.0 - wet_pool * streak_on * road), streak_cover(m) * streak_on * road);
		}
		float figure = figure_keep(m, hatch);
		float bare = figure * floor_like(c, l);
		f = mix(f, 1.0, max(cover * light_relief, figure - 0.5 * bare));
		lean *= 1.0 - max(0.7 * cover, figure - bare);
	}
	c *= mix(vec3(1.0), lean > 0.0 ? vec3(1.05, 0.95, 0.78) : vec3(0.84, 0.94, 1.08), abs(lean));
	COLOR = vec4(min(c * min(f, 1.0), vec3(1.0)), 1.0);
}
