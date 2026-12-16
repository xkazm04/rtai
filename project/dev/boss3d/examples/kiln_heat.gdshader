shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

// The mesh and these positions are in world metres. Thin out only the part
// of the stream crossing the camera's view of Rivet.
uniform vec3 nozzle;
uniform vec3 axis;
uniform vec3 worker;
uniform float time_s;
varying vec3 ray;
varying float cut;

void vertex() {
	ray = VERTEX - nozzle;
	vec3 sight = normalize(CAMERA_POSITION_WORLD - worker);
	vec3 rel = VERTEX - worker;
	float front = dot(rel, sight);
	float around = length(rel - sight * front);
	cut = 1.0 - smoothstep(-1.15, -.31, front) * (1.0 - smoothstep(.53, 1.8, around));
	cut *= smoothstep(1.7, 4.1, distance(CAMERA_POSITION_WORLD, VERTEX));
}

float hash(vec2 v) {
	vec3 p = fract(v.xyx * vec3(.1031, .1041, .0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x+p.y)*p.z);
}

float heat_noise(vec2 pos) {
	vec2 p = floor(pos);
	vec2 f = smoothstep(vec2(0.), vec2(1.), fract(pos));
	return mix(mix(hash(p),hash(p+vec2(1.,0.)),f.x),
		mix(hash(p+vec2(0.,1.)),hash(p+1.),f.x),f.y);
}

void fragment() {
	vec3 heat = COLOR.rgb * COLOR.rgb * vec3(3.2, 1.58, .69);
	float alpha = COLOR.a;
	if (UV.x > .5) {
		float z = dot(ray, axis);
		vec3 view_side = cross(axis, CAMERA_POSITION_WORLD - nozzle);
		float lateral = dot(ray,view_side) / max(.06,length(view_side));
		float r = lateral / (.31 + .43 * smoothstep(0.,3.8,z));
		vec2 uv = vec2(z * 1.35 - time_s * 34., r * 2.8);
		float f = heat_noise(uv) * .66 + heat_noise(uv * vec2(2.4,2.1)) * .34;
		float turbulent = abs(r + .16 * sin(3.8*z - 31.*time_s)) + .61*f - .27;
		float hot = 1. - smoothstep(.0, .69, turbulent);
		float spark = smoothstep(.74,.82,f) * smoothstep(.32,.68,abs(r));
		heat = mix(vec3(1.,.04,.002),vec3(3.,.79,.019),smoothstep(.0,.48,hot));
		heat = mix(heat,vec3(3.6,2.4,.74),smoothstep(.54,.91,hot)) + spark*1.6;
		alpha = (1. - smoothstep(.54,.96,turbulent)) * .84;
	}
	ALBEDO = heat;
	ALPHA = alpha * cut;
}
