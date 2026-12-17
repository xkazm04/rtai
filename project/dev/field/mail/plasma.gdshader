shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float clock = .0;
uniform float power = .0;
uniform float hostile = .0;
uniform vec2 bend = vec2(.0);
varying vec3 local;
varying float pressure;

void vertex() {
	local = VERTEX;
	float t = local.z;
	float shell = COLOR.r;
	float k = MODEL_MATRIX[3].x * 1.21 - clock * 6.14;
	float phase = t * 28. - k * .286;
	float shock = .566 + .434 * cos(phase + local.x * .311);
	float breath = .024 * sin(k + 3.14 * local.y);
	float width = mix(.136 + .076 * shock, .268 + t * .511, shell);
	width *= 1. - (.721 - .416 * shell) * t;
	width += shell * (breath + .043 * sin(t * 41. + k + local.y));
	VERTEX.xy = local.xy * width + t * t * (bend + vec2(sin(k - t * 15.), cos(k * 1.44 - t * 13.)) * .074);
	VERTEX.z = mix(-.129, (3.17 + power * 2.67 + breath * 4.1) * (.834 + .266 * shell), t);
	pressure = shock;
}

void fragment() {
	float t = local.z;
	float shell = COLOR.r;
	float phi = atan(local.x, local.y) / TAU;
	float texture_v = t * .778 - clock * 1.731;
	float gas = texture(grain, vec2(phi, texture_v)).r;
	float brush = texture(grain, vec2(2. * phi - .26 * gas, t * .376 - .517 * clock)).g;
	float flame = smoothstep(.147, .893, (.51 * gas + .764 * brush));
	float quench = (1. - smoothstep(.126, .974, t + (1. - flame) * .224));
	float rise = smoothstep(.0, .038, t);
	vec3 core = mix(vec3(2.7,.372,.421),vec3(.871,1.091,2.1),smoothstep(.0,.153,t));
	vec3 shell_color = mix(vec3(1.,.112,.211), vec3(.417,.132,1.249),smoothstep(.0,.109,t));
	float flicker = .537 + .51 * smoothstep(.273,.846,brush + .117 * flame);
	float heat = mix(.32 + .667 * pressure, .313 * flame + .102 * pressure, shell) * flicker;
	ALBEDO = mix(core, shell_color, shell);
	ALBEDO *= mix(vec3(1.), vec3(1.462,.526,1.16),hostile);
	ALPHA = heat * quench * rise * (.36 + .71 * flame) * (.923 + .184 * power);
}
