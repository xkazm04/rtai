shader_type spatial;
render_mode unshaded;
uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
varying vec3 local;
instance uniform bool airship = false;
void vertex() {
	local = VERTEX;
}
void fragment() {
	vec2 uv = vec2(.5,.5)+local.xy*vec2(.486,-.486);
	vec3 skin = texture(face,uv).rgb;
	vec3 rim = vec3(.79,.106,.007);
	float glow = smoothstep(.71,.91,1.-dot(NORMAL,VIEW));
	if(airship) {
		vec2 poster = local.xy * vec2(3.08,1.14);
		vec3 icon = texture(face,poster*vec2(.5,-.5)+.5).rgb;
		float rib = max(step(.91,cos(atan(local.y,local.z)*11.)), step(.961,cos(local.x*42.)));
		vec3 canvas = mix(vec3(.487,.006,.067),vec3(.923,.157,.021),.5-.5*local.y);
		canvas *= 1.-rib*.81;
		float stamp = 1.-smoothstep(.907,.948,length(poster));
		skin = mix(canvas,icon,stamp);
	}
	vec3 c = mix(rim,skin*1.526,smoothstep(-.4,.09,local.z));
	c += vec3(.9,.22,.038)*glow;
	ALBEDO = mix(c,vec3(.141,.032,.076),smoothstep(41.,151.,length(VERTEX)));
}
