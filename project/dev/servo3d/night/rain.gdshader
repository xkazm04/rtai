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
	vec3 drift = vec3(-2.87 + .52*size,-16.,.48);
	c.xz += drift.xz*(t-.5);
	vec3 span = normalize(cross(drift,c-CAMERA_POSITION_WORLD));
	float dist = length(c-CAMERA_POSITION_WORLD);
	float edge = smoothstep(2.4,6.7,dist) * (1.-smoothstep(27.,47.,dist));
	// Amber light catches rain in the four inclined cones.
	float r = length(c.xz);
	float a = atan(c.x,-c.z);
	float lane = abs(fract(a*2./PI+.15)-.5)*r;
	float altitude = abs(c.y - (r-5.)*.54);
	float warm = (1.-smoothstep(.2,4.6,lane+.59*altitude))*smoothstep(7.,20.,r);
	float lit = .36 + .66*smoothstep(.15,4.2,c.y) + 1.65*warm;
	visible = (.029+.086*size*size)*edge*lit*smoothstep(.05,.46,c.y);
	float width = .004 + .005*size + .00118*dist;
	VERTEX = c + span*VERTEX.x*width + drift*VERTEX.y*(.0065+.013*size);
	tint = mix(vec3(.44,.67,1.),vec3(1.,.55,.21),warm);
}

void fragment() {
	vec2 uv = abs(UV-.5)*2.;
	ALBEDO = tint;
	ALPHA = visible*(1.-uv.y*uv.y)*(1.-uv.x);
}
