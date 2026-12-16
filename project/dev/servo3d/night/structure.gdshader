shader_type spatial;
#include "res://dev/servo3d/night/noise.gdshaderinc"
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 p = world.xy + world.z*vec2(.55,.21);
	float n = grain(p*vec2(17.,6.)) * .5 + grain(p*2.7)*.5;
	vec3 c = COLOR.rgb;
	ALBEDO = c*(.53+n*.71);
	ROUGHNESS = .25+.25*n;
	METALLIC = .55;
	float beacon = step(.91,c.r) * (1.-step(.05,c.g));
	float lamp = step(.993,COLOR.a);
	vec2 uv = abs(UV-.5)*2.;
	float rim = max(uv.x,uv.y);
	float glass = mix(1.,1.27-1.11*smoothstep(.53,1.02,rim),lamp);
	EMISSION = c * max(0.,COLOR.a-.5)*(30.+47.*beacon)*glass;
}
