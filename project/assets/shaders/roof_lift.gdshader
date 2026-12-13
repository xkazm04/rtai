shader_type canvas_item;
// n39 gfx round 4 (core/render/roof_lift.gd): the city's roofs print lighter. The baked roof plates are dense
// engraving, the heaviest tone on the page; the poster's roofs are cream with ink lines. A gamma under 1 on the art's
// luminance opens the fills between the pen lines before the world print re-steps them: ink (0) and paper (1) stay,
// so the lines keep their weight. The hue rides along (a ratio on rgb), so nothing changes colour. Render only.
// In a canvas fragment COLOR already carries the texture sample times the vertex colour.

uniform float gamma_k = 0.7;   // the luminance gamma (1 = the art as baked)
uniform float keep_ink = 0.1;  // luminance under which a pixel is a pen line and keeps its weight

void fragment() {
	vec4 c = COLOR;
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float lifted = pow(clamp(l, 0.0, 1.0), gamma_k);
	float target = mix(l, lifted, smoothstep(keep_ink, keep_ink + 0.1, l));
	c.rgb = min(c.rgb * (target / max(l, 0.001)), vec3(1.0));
	COLOR = c;
}
