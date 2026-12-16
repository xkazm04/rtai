shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying float fog;
varying vec3 anchor;
varying float height_above_sea;

void vertex() {
	anchor = VERTEX;
	height_above_sea = (MODEL_MATRIX * vec4(VERTEX,1.)).y + 19.8;
}

void fragment() {
	vec3 paint = COLOR.rgb;
	float distance_fade = smoothstep(17.,352.,length(VERTEX));
	float gleam = pow(max(1.-dot(NORMAL,VIEW),0.),4.);
	float edge = smoothstep(.37,.87,gleam);
	float gold = smoothstep(.32,.68,paint.r-paint.b);
	float glass = smoothstep(.21,.41,paint.b) * (1.-smoothstep(.024,.09,paint.r));
	vec3 shade = paint*vec3(.307,.362,.563) + vec3(.007,.017,.041);
	shade += glass * vec3(.016,.109,.185)*smoothstep(.07,.83,fract(anchor.y*.217));
	shade += gold*vec3(.218,.131,.009);
	float leaf = smoothstep(.034,.12,paint.g-max(paint.r,paint.b));
	float wet = (1.-smoothstep(.2,3.54,height_above_sea));
	float height = .71+.143*smoothstep(-11.,-2.,anchor.y)+.147*smoothstep(-1.,18.,anchor.y);
	vec3 at = anchor * vec3(3.43,4.27,3.94);
	float dapples = sin(at.x+at.y) + cos(at.y-at.z*.74) + sin(at.z+at.x*.41);
	float canopy = smoothstep(1.11,1.42,dapples);
	paint += leaf * canopy * vec3(.16,.108,.021) * (1.-distance_fade);
	paint *= 1.-wet*.397;
	shade = mix(shade, vec3(.016,.143,.228), wet);
	shade += vec3(.51,.89,.76) * (1.-smoothstep(.06,.27,height_above_sea+dapples*.05));
	shade += leaf * vec3(.013,.042,.006) * canopy;
	shade *= (height-.34*edge);
	shade += vec3(.061,.098,.13) * gleam;
	float line = 1.-smoothstep(.023,.045,abs(fract(anchor.y*.406)-.5));
	shade *= 1.-.125*line*(1.-distance_fade)*(1.-leaf);
	fog = .04+.933*distance_fade;
	ALBEDO = paint*(height-.31*edge);
	EMISSION = mix(shade, vec3(.296,.467,.793), fog);
}

void light() {
	float s = dot(LIGHT,NORMAL);
	float sun = smoothstep(-.07,.041,s)*.622 + smoothstep(.47,.53,s)*.253;
	DIFFUSE_LIGHT += ATTENUATION*sun*vec3(1.,.945,.84)*(1.-fog);
}
