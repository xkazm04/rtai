shader_type sky;
uniform sampler2D city : source_color, filter_linear_mipmap, repeat_enable;
void sky() {
	vec3 d = normalize(EYEDIR);
	float angle = atan(d.x,-d.z);
	float sky_x = fract(.187+.47746483*angle);
	float sky_y = .507 - .541*asin(clamp(d.y,-1.,1.));
	vec2 uv = vec2(sky_x,clamp(sky_y,.002,.96));
	vec3 towers = textureLod(city,uv,.12).rgb;
	vec3 rim = textureLod(city,vec2(.996-uv.x,uv.y),.12).rgb;
	float blend = 1.-smoothstep(.0,.034,sky_x);
	towers = mix(towers,rim,.5*blend);
	float shore = 1.-smoothstep(.503,.555,sky_y);
	COLOR = towers*(.367+.619*shore);
}
