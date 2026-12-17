shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
instance uniform float age = 0.;
// Across the road, forward speed in m/s, severity.
instance uniform vec3 launch = vec3(1., 32., .5);
varying float heat;
varying float amber;

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 r = fract(vec3(.754877, .56984, .43881) * (id+.5));
	float t = age - .058*r.y;
	float impulse = launch.z;
	float rise = mix(-2., 9.2, r.z)*(.53+.47*impulse);
	float across = (r.y-.383) * launch.x * (8.+9.*impulse);
	float drift = launch.y * (.16+.85*r.x) + 2.4*sin(2.11*id);
	vec3 velocity = vec3(across, rise, -drift);
	vec3 pos = t*(velocity - vec3(0., t*15.3, 0.));
	float fade = 1.-smoothstep(.085+.12*r.y, .26+.17*r.z, t);
	heat = fade * (.74+.26*r.x) * (.8+.2*impulse);
	amber = r.x;
	if (t<0. || pos.y<-.408 || r.x>impulse+.045) {
		heat = 0.;
	}
	// Project instantaneous relative velocity into the chase camera. The
	// streak lies in view space, so even a rearward spark keeps its width.
	vec4 point = MODELVIEW_MATRIX*vec4(pos,1.);
	heat *= smoothstep(1.6,4.7,-point.z);
	velocity.y -= 30.6*t;
	velocity.z += launch.y;
	vec3 ray = mat3(MODELVIEW_MATRIX)*velocity;
	vec2 motion = ray.xy + point.xy*ray.z/max(.25,-point.z);
	vec2 along = normalize(motion+vec2(.0001));
	vec2 crosswise = vec2(-along.y,along.x);
	float trail = clamp(length(motion)*.013, .053, .429);
	float span = .051+.041*r.y;
	vec2 sign_uv = UV*2.-1.;
	point.xy += (along*trail*sign_uv.x + crosswise*span*sign_uv.y)*heat;
	POSITION = PROJECTION_MATRIX*point;
}

void fragment() {
	vec2 p = UV*2.-1.;
	float d = abs(p.y)/(.75+.25*p.x);
	float end = 1.-smoothstep(.55,1.,abs(p.x));
	float core = (1.-smoothstep(.03,.24,d))*end;
	float halo = pow(max(0.,1.-d),2.)*(1.-p.x*p.x);
	vec3 gold = mix(vec3(1.,.497,.074), vec3(1.,.948,.594), amber);
	ALBEDO = vec3(1.,.117,.009)*halo*1.41 + gold*core*2.761;
	ALPHA = heat;
}
