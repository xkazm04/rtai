// Recoil in the current drawing's UVs. Keep the bolted apron or planted boots in place.
// The cream edge and dark groove are clipped by the actual painted plate.
shader_type canvas_item;

instance uniform vec2 grid = vec2(1.0);
instance uniform vec2 kick = vec2(0.0);
instance uniform float mount = 0.9;
instance uniform float stamp = 0.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 cell = floor(UV * grid);
	vec2 local = UV * grid - cell;
	float weight = 1.0 - smoothstep(mount - 0.44, mount, local.y);
	vec2 source = local - kick * weight;
	vec2 half_texel = TEXTURE_PIXEL_SIZE * grid * 0.5;
	vec2 at = clamp(source, half_texel, vec2(1.0) - half_texel);
	vec4 plate = texture(TEXTURE, (cell + at) / grid);
	if (any(lessThan(source, vec2(0.0))) || any(greaterThan(source, vec2(1.0)))) {
		plate.a = 0.0;
	}
	vec2 wound = source - vec2(0.5, mount - 0.45);
	// The dark collar keeps the strike legible on cream armour and muzzle flash.
	// Two crossed bevels taper from the point of contact across the upper plate.
	vec2 bevel = mat2(vec2(0.90, 0.44), vec2(-0.44, 0.90)) * wound;
	float slash = abs(bevel.x) / 0.145 + abs(bevel.y) / 0.031;
	float chip = abs(bevel.x) / 0.035 + abs(bevel.y) / 0.084;
	float notch = min(slash, chip);
	vec3 cream = vec3(0.949, 0.910, 0.835);
	float lit = smoothstep(0.06, 0.38, dot(plate.rgb, vec3(0.299, 0.587, 0.114)));
	plate.rgb = mix(plate.rgb, cream, 0.38 * lit * stamp);
	plate.rgb = mix(plate.rgb, vec3(0.106, 0.082, 0.090), stamp * (1.0 - smoothstep(0.92, 1.24, notch)));
	plate.rgb = mix(plate.rgb, cream, stamp * (1.0 - smoothstep(0.52, 0.75, notch)));
	COLOR = plate * tint;
}
