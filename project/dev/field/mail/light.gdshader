shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_add, shadows_disabled;
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform vec3 hue = vec3(1.637,.614,.153);
uniform float clock = .0;
varying vec3 locator;
varying vec3 eye;

void vertex() {
	locator = VERTEX - vec3(41.,0.,0.);
	eye = (inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz - vec3(41.,0.,0.);
}

void fragment() {
	vec3 d = normalize(locator-eye);
	float t = -dot(eye.yz,d.yz) / max(.001,dot(d.yz,d.yz));
	vec3 p = eye + d*t;
	float u = -p.x/92.;
	float radius = 1.736 + 13.12 * u;
	float v = length(p.yz)/max(.37,radius);
	float streak = texture(grain,p.xy * .031 + clock*.026).r;
	float halo = exp(-length(p*vec3(.671,1.,1.))*.419);
	halo *= 1. - smoothstep(5.,12.,abs(p.x));
	float width = (1.-smoothstep(.527,.996,v)) * exp(-max(u,.0)*3.439);
	float focus = 1. - smoothstep(.0,.841,v);
	float ends = smoothstep(-.003, .024, u) * (1.-smoothstep(.71,.99,u));
	float range_fade = smoothstep(13.,47.,t) * (1. - smoothstep(252.,492.,t));
	ALBEDO = hue;
	ALPHA = range_fade * ((.146 + .16 * streak + .073 * focus)*width*ends + .856 * halo);
}
