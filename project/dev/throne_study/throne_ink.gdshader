shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform sampler2D roof : source_color, filter_linear, repeat_disable;
uniform sampler2D side : source_color, filter_linear, repeat_disable;
uniform sampler2D front : source_color, filter_linear, repeat_disable;
uniform sampler2D rear : source_color, filter_linear, repeat_disable;

// The print stays on the steel, including when a planted wheel turns under the mudguard.
varying vec3 local;
varying float facet;

void vertex() {
	local = VERTEX;
	vec3 light_dir = normalize(vec3(-0.45, 0.85, -0.3));
	facet = dot(normalize(MODEL_NORMAL_MATRIX * NORMAL), light_dir);
}

void fragment() {
	vec3 ink = vec3(0.0086, 0.0065, 0.011);
	vec3 pigment = COLOR.rgb;
	vec4 cut = vec4(0.0);
	if (UV2.x > 3.5) {
		cut = texture(rear, UV);
	} else if (UV2.x > 2.5) {
		cut = texture(front, UV);
	} else if (UV2.x > 1.5) {
		cut = texture(side, UV);
	} else if (UV2.x > 0.5) {
		// The horizontal artwork has twice the film density. Average a footprint on the roof.
		vec2 dx = dFdx(UV) * 0.32;
		vec2 dy = dFdy(UV) * 0.32;
		cut = (texture(roof, UV + dx + dy) + texture(roof, UV + dx - dy)
			+ texture(roof, UV - dx + dy) + texture(roof, UV - dx - dy)) * 0.25;
	}
	pigment = mix(pigment, cut.rgb, cut.a);
	float band = 0.59 + 0.23 * step(-0.15, facet) + 0.22 * step(0.58, facet);
	float thread = sin(dot(local, vec3(79.0, -57.0, 39.0)));
	float rim = abs(dot(NORMAL, VIEW));
	ALBEDO = mix(ink, pigment * (band + thread * 0.055), smoothstep(0.08, 0.21, rim));
}
