shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, fog_disabled;

uniform float opacity;
varying vec3 local;
void vertex() {
	local = VERTEX;
}

void fragment() {
	float rim = 1.-max(dot(VIEW,NORMAL),0.);
	float line = smoothstep(.47,.91,rim);
	float scan = smoothstep(.48,.86,sin(local.y*81.));
	ALBEDO = vec3(.057,1.549,1.756) + line*vec3(.397,.244,.443);
	ALPHA = opacity * (.041+.133*scan+.621*line);
}
