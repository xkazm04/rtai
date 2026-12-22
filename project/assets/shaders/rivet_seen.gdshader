shader_type canvas_item;
// n44 seen (features/characters/rivet_seen.gd): Rivet's second print, over whatever covers him. His inks go on in
// full (the brush outline, the collar's stripes, the paper keyline round him: card_keyline.gdshader's), his flat
// fills at `fill`, so what is in front of him shows through his flats and never through his outline. Over himself
// the same colours land on themselves. The vertex colour carries the sheet's grade and his own fade.

uniform vec4 paper : source_color = vec4(0.949, 0.910, 0.835, 1.0);  // palette.json `paper`
uniform float width_px = 1.0;   // the keyline's width in screen pixels
uniform float strength = 0.9;   // the keyline's opacity (CardKeyline); 0 = the cards have none
uniform float fill = 0.55;       // how strongly his flat fills print
uniform float ink_lo = 0.10;    // luminance below which a texel is ink ...
uniform float ink_hi = 0.24;    // ... and above which it is a flat
uniform float red_gate = 0.30;  // red over the other channels: the hazard collar prints in full

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 d = fwidth(UV) * width_px;
	vec2 e = d * 0.7071;
	float a = max(texture(TEXTURE, UV + vec2(d.x, 0.0)).a, texture(TEXTURE, UV - vec2(d.x, 0.0)).a);
	a = max(a, max(texture(TEXTURE, UV + vec2(0.0, d.y)).a, texture(TEXTURE, UV - vec2(0.0, d.y)).a));
	a = max(a, max(texture(TEXTURE, UV + e).a, texture(TEXTURE, UV - e).a));
	a = max(a, max(texture(TEXTURE, UV + vec2(e.x, -e.y)).a, texture(TEXTURE, UV + vec2(-e.x, e.y)).a));
	float k = smoothstep(0.35, 0.65, a) * strength * (1.0 - smoothstep(0.35, 0.65, c.a));
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float ink = 1.0 - smoothstep(ink_lo, ink_hi, lum);
	ink = max(ink, smoothstep(red_gate, red_gate + 0.1, c.r - max(c.g, c.b)));
	c.a *= mix(fill, 1.0, ink);
	c.rgb = mix(c.rgb, paper.rgb, k * (1.0 - c.a));
	c.a = max(c.a, k);
	COLOR = c * modulate;
}
