shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;

// A narrow contact line only on the near side of a depth break. The second
// pass picks up interruptions in the lacquer where metal plates fold or meet.
uniform sampler2D depth_map : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normal_map : hint_normal_roughness_texture, filter_nearest, repeat_disable;

void vertex() {
	POSITION = vec4(VERTEX.xy,1.,1.);
}

float depth_at(vec2 uv, mat4 projection) {
	float d = textureLod(depth_map,uv,0.).x;
	return 1./max(.0001,d*projection[2].w+projection[3].w);
}

vec2 contour(vec2 st, vec3 n, float depth, mat4 projection) {
	vec3 adjacent = textureLod(normal_map,st,0.).rgb*2.-1.;
	float delta = depth_at(st,projection)/depth-1.;
	float rise = smoothstep(.012,.036,delta);
	float crease = clamp(1.-dot(n,adjacent),0.,1.);
	crease *= 1.-smoothstep(.007,.027,abs(delta));
	return vec2(rise,crease);
}

void fragment() {
	vec2 uv=SCREEN_UV;
	float z=depth_at(uv,INV_PROJECTION_MATRIX);
	vec3 n=textureLod(normal_map,uv,0.).rgb*2.-1.;
	vec2 px=clamp(VIEWPORT_SIZE.y/715.,1.,2.183)/VIEWPORT_SIZE;
	vec2 d=vec2(px.x,0.);
	vec2 e=vec2(0.,px.y);
	vec2 a=contour(uv+d,n,z,INV_PROJECTION_MATRIX);
	vec2 b=contour(uv-d,n,z,INV_PROJECTION_MATRIX);
	vec2 c=contour(uv+e,n,z,INV_PROJECTION_MATRIX);
	vec2 f=contour(uv-e,n,z,INV_PROJECTION_MATRIX);
	float silhouette=smoothstep(.15,1.21,a.r+b.r+c.r+f.r);
	float seam=smoothstep(.3,1.23,a.g+b.g+c.g+f.g);
	float distance_fade=1.-smoothstep(8.9,19.82,z);
	float dark=max(.874*silhouette,.622*seam);
	ALBEDO=vec3(.012,.004,.014);
	ALPHA=dark*distance_fade;
}
