shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"

uniform float clock = 0.;
varying vec3 world;
varying vec3 face;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	face = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec3 d = world - vec3(89., 31., -221.);
	float x = length(d.xz) * sign(d.x);
	float theta = atan(d.y, x + .00001);
	float wave = .5 + .5 * sin(theta * 4. - clock * 1.6);
	float chase = pow(wave, 4.);
	vec3 tint = COLOR.rgb;
	float led = smoothstep(.49,.856,max(tint.r,tint.b));
	float window = step(.324, tint.g) * step(tint.b,.47);
	float radius = length(vec2(x,d.y));
	float aura = 1. - smoothstep(4., 46.,radius);
	float heat = .913 + .57 * wave + 3.26 * chase + 1.21 * aura;
	float flash = thunder(clock);
	float shade = .362 + .291 * face.y + .067 * cos(theta*3.) + .223*flash;
	vec3 steel = tint * (vec3(.243,.321,.477)*shade + vec3(.132,.043,.249)*wave);
	vec3 bulb = mix(tint * heat,tint * vec3(.434,.417,.81) * (.77 + .16 * wave),window);
	vec3 c = mix(steel,bulb,led);
	c += vec3(.172,.017,.241) * (.36 + .67 * aura) * (.5 + wave);
	float dist = length(VERTEX);
	ALBEDO = veiling(c,vec3(.051,.042,.153),dist,world.y);
}
