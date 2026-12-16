shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform sampler2D roof : source_color, filter_linear, repeat_disable;
uniform sampler2D side : source_color, filter_linear, repeat_disable;
uniform sampler2D front : source_color, filter_linear, repeat_disable;
uniform sampler2D rear : source_color, filter_linear, repeat_disable;

// The print stays on the steel, including when a planted wheel turns under the mudguard.
// Project one finished screen pixel back onto the printed face.
uniform float footprint = 1.0;
varying vec3 local;
varying float facet;
varying float rim;

void vertex() {
	local = VERTEX;
	vec3 light_dir = normalize(vec3(-0.45, 0.85, -0.3));
	// The springs shear the model. Transform the face by its inverse transpose,
	// so a horizontal deck stays horizontal under a hard lean. Orthographic rays are parallel.
	mat3 m = mat3(MODEL_MATRIX);
	vec3 yz = cross(m[1], m[2]);
	mat3 cofactors = mat3(yz, cross(m[2], m[0]), cross(m[0], m[1]));
	vec3 face = normalize(cofactors * NORMAL) * sign(dot(m[0], yz));
	facet = dot(face, light_dir);
	rim = abs(dot(face, INV_VIEW_MATRIX[2].xyz));
}

vec4 printed(sampler2D panel, vec2 uv, vec2 dx, vec2 dy) {
	return (texture(panel, uv) +
		texture(panel, uv + dx) + texture(panel, uv - dx) +
		texture(panel, uv + dy) + texture(panel, uv - dy) +
		texture(panel, uv + dx + dy) + texture(panel, uv + dx - dy) +
		texture(panel, uv - dx + dy) + texture(panel, uv - dx - dy)) / 9.0;
}

void fragment() {
	// The roof art is denser than this film even at 1:1. Ease from a 0.45 texel
	// radius there to 0.60 at half scale, then follow the full pixel footprint.
	float radius = max(0.30 * footprint, 0.30 + 0.15 * footprint);
	vec2 dx = dFdx(UV) * radius;
	vec2 dy = dFdy(UV) * radius;
	vec3 ink = vec3(0.0086, 0.0065, 0.011);
	vec3 pigment = COLOR.rgb;
	vec4 cut = vec4(0.0);
	if (UV2.x > 3.5) {
		cut = printed(rear, UV, dx, dy);
	} else if (UV2.x > 2.5) {
		cut = printed(front, UV, dx, dy);
	} else if (UV2.x > 1.5) {
		cut = printed(side, UV, dx, dy);
	} else if (UV2.x > 0.5) {
		cut = printed(roof, UV, dx, dy);
	}
	pigment = mix(pigment, cut.rgb, cut.a);
	float band = 0.59 + 0.23 * step(-0.15, facet) + 0.22 * step(0.58, facet);
	float phase = dot(local, vec3(79.0, -57.0, 39.0));
	float thread = sin(phase) * (1.0 - smoothstep(2.4, 5.4, fwidth(phase) * footprint));
	ALBEDO = mix(ink, pigment * (band + thread * 0.055), smoothstep(0.08, 0.21, rim));
}
