shader_type canvas_item;
render_mode unshaded;

// The source sheets have no mip chain. A helmet is only a dozen pixels at
// street scale. Integrate four subpixel samples before the ink wash so the
// printed dots do not switch on and off as the driver turns.
uniform bool upright = false;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 x = dFdx(UV) * 0.26;
	vec2 y = dFdy(UV) * 0.26;
	vec4 c = 0.25 * (
		texture(TEXTURE, UV - x - y) + texture(TEXTURE, UV + x - y)
		+ texture(TEXTURE, UV - x + y) + texture(TEXTURE, UV + x + y)
	);
	float plate = smoothstep(0.06, 0.32, max(c.r, max(c.g, c.b)));
	float disc = smoothstep(0.05, 0.27, c.r - c.b);
	vec3 teal = mix(c.rgb, vec3(0.32, 1.0, 0.88), 0.34 * plate);
	if (!upright) {
		// The separate arms carry a glow beyond their ink contour. Narrow
		// its outer stroke to keep an elbow against a light roof.
		float edge = smoothstep(0.62, 0.96, c.a);
		teal *= 0.34 + 0.66 * edge;
		c.a *= smoothstep(0.15, 0.60, c.a);
	}
	c.rgb = mix(teal, c.rgb * 1.12, disc);
	c.a *= 1.0 - 0.14 * plate * (1.0 - disc);
	if (upright) {
		c.a *= 1.0 - smoothstep(0.54, 0.67, fract(UV.y * 5.0));
	}
	COLOR = c * tint;
}
