shader_type canvas_item;
// n45 kronk-seen (kronk_seen.gd): Kronk's painted parts in soot. The browns he shares with Rivet go dark and cold
// (a low, flat iron with some of its rust left), the orange of his hazard stripes and lamps prints as painted.
// The vertex colour (his hit flash, his see-through) is multiplied on after; a flash also lifts the soot, or a
// hit on him would not show. Shapes drawn with no texture sample white and pass through untouched.

uniform float lum_k = 0.5;      // the paint's lightness that is left in the soot
uniform float rust = 0.62;      // the paint's own hue that is left in it
uniform vec3 iron = vec3(0.92, 0.98, 1.10);  // the cold it is mixed with
uniform float edge = 0.2;       // what the paint's own lights keep over the soot: plates, bolts and chains still read
uniform float stripes = 1.0;    // how much of the hazard orange prints as painted
uniform vec4 flash = vec4(0.06, 0.06, 0.055, 1.0);  // what a hit adds to it: pale, never orange
uniform float warm_lo = 0.46;   // red over blue: below this a texel is soot ...
uniform float warm_hi = 0.60;   // ... above it hazard paint or a lamp

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float hot = smoothstep(warm_lo, warm_hi, c.r - c.b) * stripes;
	hot = max(hot, smoothstep(0.97, 1.0, min(c.r, min(c.g, c.b))));
	float lift = clamp((tint.r - 1.0) * 3.0, 0.0, 1.0);
	vec3 soot = min(mix(lum * iron, c.rgb, rust) * lum_k, vec3(1.0));
	soot += iron * edge * (1.0 - 0.6 * lift) * smoothstep(0.45, 0.8, lum);
	soot += flash.rgb * lift * smoothstep(0.08, 0.3, lum);  // the ink stays ink
	COLOR = vec4(mix(soot, c.rgb, hot), c.a) * tint;
}
