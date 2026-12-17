shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float clock;
varying vec3 world;
varying vec3 item;

void vertex() {
	item = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float slide = mod(clock * 8.92, 20.) - 10.;
	world.z -= slide * sign(world.x);
	VERTEX.z -= slide * sign(world.x);
}

void fragment() {
	float d = length(VERTEX);
	vec2 uv = item.xz*vec2(.153,.087)+item.y*.119;
	float grainy = texture(grain,uv).g;
	float band = abs(mod(item.z,20.)-10.);
	float cap = smoothstep(2.31,4.23,band);
	float side = abs(abs(world.x)-25.6);
	float crust = smoothstep(.91,2.1,side);
	float heat = .526 + .342*grainy - .21*cap - .291*crust;
	vec3 glaze = vec3(.39,.051,.021) + heat*heat*vec3(3.55,.604,.102);
	vec3 fog = air(-CAMERA_POSITION_WORLD.z + min(242.,d*.282));
	float fade = smoothstep(72.,465.,d);
	ALBEDO = mix(veiling(glaze,fog,d,world.y),fog,fade);
}
