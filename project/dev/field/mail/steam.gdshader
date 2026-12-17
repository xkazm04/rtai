shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "weather.gdshaderinc"
uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float clock = 0.;
varying vec2 point;
varying float delay;

void vertex() {
	float h = COLOR.r > .6 ? 79. : 143.;
	float y = h < 90. ? 130. : 148.;
	point = vec2((VERTEX.x - (VERTEX.y - y) * .269) / h, (VERTEX.y - y) / h);
	VERTEX.x -= .5 * h;
	delay = MODEL_MATRIX[3].z * .007;
}

void fragment() {
	vec2 p = point;
	float warm = step(.58, COLOR.r);
	float d = length(VERTEX);
	vec2 uv = vec2(p.x + sin(p.y * 6.48 + clock * .315) * .077, p.y - clock * .066);
	float moisture = texture(grain, uv * .732).r - .466;
	float v = texture(clouds, uv * vec2(.677,.403) + moisture * .091 + delay).b;
	float body = texture(clouds, uv * vec2(1.12,.87) + .08 * v + .23 * delay).r;
	v += .756 * body;
	float radius = .259 - warm * .142 + .247 * p.y;
	float foam = smoothstep(.081,.423, v + .542 * moisture);
	float edge = 1. - smoothstep(.16, 1., abs(p.x - .5 + moisture * .083) / radius);
	float stack = smoothstep(.0,.037,p.y) * (1. - smoothstep(.33,1.,p.y));
	vec3 steam = mix(vec3(.179,.317,.394),vec3(.132,.073,.06),warm);
	vec3 soot = mix(steam * (.53 + foam), air(-CAMERA_POSITION_WORLD.z), smoothstep(97.,427.,d));
	ALBEDO = soot + COLOR.rgb * (.081 + .373 * foam) * exp(-p.y * 9.);
	ALPHA = stack * edge * (.313 + .536 * foam) * (1. - smoothstep(226.,781.,d));
}
