shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying float fog;
varying vec3 anchor;

void vertex() {
	anchor = VERTEX;
}

void fragment() {
	vec3 paint = COLOR.rgb;
	float distance_fade = smoothstep(13.,343.,length(VERTEX));
	float gleam = pow(max(1.-dot(NORMAL,VIEW),0.),4.);
	float edge = smoothstep(.37,.87,gleam);
	float gold = smoothstep(.32,.68,paint.r-paint.b);
	float glass = smoothstep(.21,.41,paint.b) * (1.-smoothstep(.024,.09,paint.r));
	vec3 shade = paint*vec3(.307,.362,.563) + vec3(.007,.017,.041);
	shade += glass * vec3(.016,.109,.185)*smoothstep(.07,.83,fract(anchor.y*.217));
	shade += gold*vec3(.218,.131,.009);
	float height = .84+.16*smoothstep(-1.,18.,anchor.y);
	shade *= (height-.34*edge);
	shade += vec3(.061,.098,.13) * gleam;
	float line = 1.-smoothstep(.023,.045,abs(fract(anchor.y*.406)-.5));
	shade *= 1.-.145*line*(1.-distance_fade);
	fog = .04+.933*distance_fade;
	ALBEDO = paint*(height-.31*edge);
	EMISSION = mix(shade, vec3(.313,.516,.832), fog);
}

void light() {
	float s = dot(LIGHT,NORMAL);
	float sun = smoothstep(-.07,.041,s)*.622 + smoothstep(.47,.53,s)*.253;
	DIFFUSE_LIGHT += ATTENUATION*sun*vec3(1.,.945,.84)*(1.-fog);
}
