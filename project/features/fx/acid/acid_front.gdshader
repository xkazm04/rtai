shader_type canvas_item;
// A foreground silhouette of the acid yard (AcidFront): full at the frame's edge, gone well before the middle, and
// open around every living hostile, so it never hides a threat.

uniform vec2 foes[12];
uniform float clear_px = 110.0;
uniform float strength = 0.94;

void fragment() {
	vec2 d = abs(SCREEN_UV * 2.0 - 1.0);
	float a = smoothstep(0.50, 0.80, max(d.x, d.y));
	vec2 px = SCREEN_UV / SCREEN_PIXEL_SIZE;
	for (int i = 0; i < 12; i++) {
		a *= smoothstep(0.55, 1.0, distance(px, foes[i]) / clear_px);
	}
	COLOR.a *= a * strength;
}
