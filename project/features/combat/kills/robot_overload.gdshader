// n36 routes2 W2: the war machine's lights failing one by one under its electric overload
// (RobotDeathOverload). A lit pixel (bright and warm: the cockpit windows, the beacon bar, the
// grilles) above `lit_below` of the drawn cell (the hazard-striped feet stay paint) belongs to a
// block of `block_px` texels; each block goes dark at its own hashed tick between fail_from and
// fail_to, blinking for the last FLICKER ticks before (held still under reduced motion). `flare`
// lights every lamp at once (the last surge); `dim` darkens the whole husk after it.
shader_type canvas_item;

const float FLICKER = 8.0;

uniform vec4 cell = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 cell_px = vec2(288.0, 288.0);
uniform float age = 0.0;
uniform float fail_from = 8.0;
uniform float fail_to = 48.0;
uniform float flare = 0.0;
uniform float dim = 0.0;
uniform float block_px = 12.0;
uniform float lit_below = 0.66;
uniform bool still = false;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec4 c = COLOR;
	vec2 l = (UV - cell.xy) / cell.zw;
	float lum = max(c.r, max(c.g, c.b));
	float lit = smoothstep(0.6, 0.75, lum) * smoothstep(0.25, 0.4, c.r - c.b) * step(l.y, lit_below);
	vec2 block = floor(l * cell_px / block_px);
	float t_fail = mix(fail_from, fail_to, hash(block));
	float off = step(t_fail, age);
	if (!still && age > t_fail - FLICKER && age < t_fail) {
		off = step(0.5, hash(block + vec2(floor(age / 2.0), 7.0)));
	}
	c.rgb = mix(c.rgb, c.rgb * vec3(0.24, 0.21, 0.23), lit * off);
	c.rgb = mix(c.rgb, vec3(1.0, 0.98, 0.92), lit * flare);
	c.rgb *= 1.0 - dim;
	COLOR = c;
}
