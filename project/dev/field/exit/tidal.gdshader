shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D city : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D water : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float time;
varying vec3 world;
varying vec3 local;
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	local = VERTEX;
}
void fragment() {
	vec2 patch = world.xz * vec2(.036,.103);
	vec2 wave = texture(water,patch+time*vec2(.003,.051)).rg;
	float swell = texture(water,patch.yx*1.434 + time*vec2(.019,-.041)).r;
	vec2 current = (wave-.5)*.291+vec2(.16,.131)*(swell-.47);
	vec3 d = normalize((INV_VIEW_MATRIX * vec4(-VIEW,0.)).xyz);
	float angle = atan(d.x,-d.z);
	float depth = clamp(-d.y, .0, .62);
	float sky_x = fract(.187+.47746483*angle+current.x*.176);
	float sky_y = .522 - depth*.294+current.y*.187;
	vec3 reflection = textureLod(city,vec2(sky_x,sky_y),1.).rgb;
	float sparkle = smoothstep(.49,.74,swell);
	vec3 crest = vec3(.034,.12,.183)*sparkle;
	vec3 ray = (vec4(d,0.) * MODEL_MATRIX).xyz;
	float span = (ray.x > 0. ? 103.-local.x : 103.+local.x)/max(.001,abs(ray.x));
	float quay = local.z + ray.z * span + current.x*43.;
	float lamp = pow(abs(cos(quay*.136591)),16.);
	float strip = pow(abs(cos(quay*.682955)),9.);
	float light = (lamp+.46*strip)*(1.-smoothstep(12.,51.,abs(depth*span-8.)));
	vec3 hue = mix(vec3(1.,.471,.121),vec3(.039,.741,.933),smoothstep(.05,.926,sin(quay*.212)));
	float glitter = light*(.273+.527*sparkle+.178*current.y);
	ALBEDO = vec3(.001,.003,.009)+reflection*(.376+.396*sparkle)+crest+hue*glitter;
}
