shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
#include "res://dev/servo3d/night/noise.gdshaderinc"
uniform float time_s;
varying vec3 tint;
varying float visible;

void vertex() {
	float id = float(INSTANCE_ID);
	float t = fract(hash(vec2(id,3.8))+time_s*(.88+.42*hash(vec2(id,.91))));
	float size = hash(vec2(id,.78));
	vec3 c = vec3(hash(vec2(id,16.3))-.5,1.-t,hash(vec2(id,73.2))-.5)*vec3(52.,16.,52.);
	vec3 drift = vec3(-2.2,-16.,.48);
	c.xz += drift.xz*(t-.5);
	vec3 span = normalize(cross(drift,c-CAMERA_POSITION_WORLD));
	float dist = length(c-CAMERA_POSITION_WORLD);
	float edge = smoothstep(2.1,6.4,dist) * (1.-smoothstep(27.,47.,dist));
	visible = (.035+.079*size)*edge*smoothstep(.04,.67,c.y);
	vec3 pt = c + span*VERTEX.x*(.008+.008*size+.00083*dist)+drift*VERTEX.y*(.006+.018*size);
	VERTEX = pt;
	tint = mix(vec3(.39,.66,1.),vec3(1.,.51,.19),smoothstep(13.,22.,length(c.xz)));
}
void fragment() {
	vec2 uv = abs(UV-.5)*2.;
	ALBEDO = tint;
	ALPHA = visible*(1.-uv.y*uv.y)*(1.-uv.x);
}
