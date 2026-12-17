shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
#include "weather.gdshaderinc"
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform float clock;
varying vec3 world;
varying vec3 local;
varying float heat;

void vertex() {
	local = VERTEX;
	heat = 1.;
	if (COLOR.b < .5) {
		// All vertices of one spark have the same Z seed.
		float r = fract(VERTEX.z * 11.29);
		float a = fract(r * 15.401 + clock * (.531 + .576 * r));
		VERTEX.y = -15. + (VERTEX.y + 18.37) * a * (1.-.69*a) * 2.85;
		VERTEX.x = 1.39 + (VERTEX.x - 1.39) * (.16+1.21*a);
		heat = smoothstep(.0,.13,a) * (1.-smoothstep(.41,.97,a));
	} else {
		float drop = clamp((13.63 - VERTEX.y)/31., .0,1.);
		VERTEX.x += .347 * sin(drop * 31.7 - 11.73 * clock) * drop;
		VERTEX.z += .496 * cos(drop * 18.4 - 9.41 * clock) * drop;
	}
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec2 uv = vec2(local.x + local.z, local.y + clock*22.2);
	float grit = texture(grain, uv * vec2(.492,.067)).r;
	float middle = smoothstep(.21,.76,grit);
	vec3 metals = mix(vec3(2.49,.129,.012),vec3(7.46,2.77,.429),middle);
	float dist = length(VERTEX);
	vec3 charge = mix(metals, vec3(5.3,1.19,.176),step(COLOR.b,.5));
	ALBEDO = charge;
	ALPHA = heat * (1.-smoothstep(74.,432.,dist));
}
