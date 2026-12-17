shader_type spatial;
render_mode cull_disabled;
uniform sampler2D silk : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float time;
instance uniform float panel = 0.;
varying vec3 local;
void vertex() {
	local = VERTEX;
	if (UV2.x>8.5) {
		float pressure = sin(time*2.7+UV.y*5.26+panel);
		float shift = sin(UV.y*3.141593);
		VERTEX.z += shift*pressure*(.23+.071*sin(UV.x*18.+time*3.4));
	}
}
void fragment() {
	vec3 base = COLOR.rgb;
	vec3 ink = vec3(.0);
	float metal = .41;
	if(UV2.x>8.5) {
		vec2 uv = vec2((panel+.008+UV.x*.984)*.25,1.-UV.y);
		vec3 dye = texture(silk,uv).rgb;
		float lamp = .5+.5*cos(time*1.14+floor(panel)*2.1);
		float fold = .83+.11*sin(UV.x*19.41+UV.y*5.23+local.z);
		float stripe = smoothstep(.192,.28,abs(UV.x-.5));
		float seam = smoothstep(.472,.488,abs(UV.x-.5));
		float shade = .8+.19*lamp+.12*stripe;
		base = mix(dye,vec3(.537,.21,.019),seam);
		ink = base*fold*shade*(.333+.159*lamp);
		metal = .073;
	} else {
		ink = base*.346;
		if (base.g>.86) ink *= 4.12;
	}
	ALBEDO = base*.784;
	EMISSION = ink;
	ROUGHNESS = .541;
	METALLIC = metal;
}
