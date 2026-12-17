shader_type canvas_item;
render_mode unshaded, blend_disabled;

// Photomechanical print. A fine, imperfect edge shares the same grain
// as the two hatching passes. Only solid inks survive the colour key.
uniform sampler2D capture : hint_screen_texture, filter_linear, repeat_disable;

float grain(vec2 p) {
	vec3 v = fract(p.xyx * vec3(.1031, .11369, .13787));
	v += dot(v, v.yzx + 19.19);
	return fract((v.x + v.y) * v.z);
}

float brightness(vec3 rgb) {
	return dot(rgb, vec3(.238, .631, .131));
}

float plate(vec2 uv) {
	return brightness(textureLod(capture, uv, 0.).rgb);
}

float engraved(float cut, float width, float feather) {
	float stripe = abs(fract(cut) - .5);
	return 1. - smoothstep(width - feather, width + feather, stripe);
}

void fragment() {
	vec2 pixel = SCREEN_PIXEL_SIZE;
	float scale = max(.83, (1. / pixel.y) / 800.);
	vec2 p = FRAGCOORD.xy / scale;
	float pulp = grain(floor(FRAGCOORD.xy));
	float grit = grain(floor(p * .453));
	float rag = .63 * pulp + .37 * grit - .5;
	vec2 uv = SCREEN_UV + vec2(rag, rag * -.76) * pixel * .66;
	vec3 src = textureLod(capture, uv, 0.).rgb;
	float middle = brightness(src);
	vec2 width = pixel * (1.34 + rag * .82) * scale;
	float east = plate(uv + vec2(width.x, 0.));
	float west = plate(uv - vec2(width.x, 0.));
	float north = plate(uv + vec2(0., width.y));
	float south = plate(uv - vec2(0., width.y));
	float hi = max(max(east, west), max(north, south));
	float lo = min(min(east, west), min(north, south));
	float edge = max(hi - middle, .56 * (hi - lo));
	float key = smoothstep(.092, .19, edge + rag * .034);
	float body = smoothstep(.189, .773, middle + rag * .057);
	float wobble = .096 * rag + .049 * sin(p.x * .113 + p.y * .071);
	float a = engraved((p.x + .653 * p.y) * .221 + wobble, .17, .11);
	float b = engraved((p.x - 1.672 * p.y) * .134 - wobble * .71, .107, .097);
	float bias = .228 + .023 * rag;
	float ink = .084 + .848 * smoothstep(.23, .79, body);
	ink += .194 * smoothstep(.78, .97, body);
	ink -= .527 * a * (1. - smoothstep(.55, .91, body));
	ink -= .402 * b * (1. - smoothstep(.27, .61, body));
	ink = clamp(ink, 0., 1.) * (1. - key * .928);
	ink *= smoothstep(bias - .15, bias + .17, middle);
	vec3 black = vec3(.027, .032, .046);
	vec3 paper = vec3(.973, .956, .914);
	vec3 finish = mix(black, paper, ink);
	float scarlet = smoothstep(.242, .443, src.r - max(src.g, src.b)) * (1. - smoothstep(.37, .59, src.g));
	float cyan = smoothstep(.262, .487, min(src.g, src.b) - src.r) * smoothstep(.693, .918, src.g);
	finish = mix(finish, mix(vec3(.393, .004, .011), vec3(.997, .059, .102), min(1., ink + .41)) * (1. - .174 * a), scarlet);
	finish = mix(finish, vec3(.117, .918, .838) * (.79 + ink * .24), cyan);
	vec2 frame = SCREEN_UV * 2. - 1.;
	finish *= 1. - .18 * smoothstep(.51, 2., dot(frame, frame));
	COLOR = vec4(finish + rag * (.048 + .049 * ink), 1.);
}
