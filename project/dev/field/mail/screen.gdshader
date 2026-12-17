shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "weather.gdshaderinc"
uniform sampler2D image : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float clock = .0;
void fragment() {
	float d = length(VERTEX);
	vec3 ink = texture(image, UV).rgb;
	float led = .927 + .071 * sin(UV.y * 768. + clock * 4.);
	vec3 c = ink * led * (1.317 + .213 * cos(clock * 2.796));
	ALBEDO = veiling(c, air(-CAMERA_POSITION_WORLD.z), d, .0);
}
