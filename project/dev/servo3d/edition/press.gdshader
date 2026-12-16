shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D plate : hint_screen_texture, filter_linear, repeat_disable;

// The grain stays on the page, independent of the camera and the simulation clock.
float fleck(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float grey(vec3 c) {
	return dot(c,vec3(.3,.57,.13));
}
void fragment() {
	vec2 p = FRAGCOORD.xy;
	float grain = fleck(floor(p));
	float wool = fleck(floor(p*.57));
	float fiber = fleck(floor(vec2(p.x-.55*p.y,p.y+.53*p.x)*vec2(.124,.55)));
	vec2 nib = vec2(grain,wool) - .5;
	vec2 at = SCREEN_UV + SCREEN_PIXEL_SIZE*(.41*nib + .29*(fiber-.5));
	vec2 dx = vec2(SCREEN_PIXEL_SIZE.x,0.) * 1.26;
	vec2 dy = vec2(0.,SCREEN_PIXEL_SIZE.y) * 1.02;
	vec3 impression = texture(plate,at).rgb;
	float tone = grey(impression);
	float left = grey(texture(plate,at-dx).rgb);
	float right = grey(texture(plate,at+dx).rgb);
	float top = grey(texture(plate,at-dy).rgb);
	float bottom = grey(texture(plate,at+dy).rgb);
	float slope = length(vec2(left-right, top-bottom));
	float inside = smoothstep(.073,.34,tone-min(left,bottom));
	float line = smoothstep(.067,.37,slope);
	float mid = smoothstep(.15,.43,tone)*(1.-smoothstep(.59,.84,tone));
	float dye = clamp(.47*grain+.29*wool+.24*fiber,0.,1.);
	float hatch = sin(1.63*(p.y+.53*p.x) + 1.74*fiber + 1.85*grain);
	vec3 black = vec3(.111,.087,.072);
	vec3 color = mix(impression, black, line*(.13+.58*inside)*(.62+.51*grain));
	color = mix(color, black, smoothstep(.4,.86,hatch)*mid*(.14+.24*fiber));
	color += (dye-.5)*(.117+.032*mid);
	color += step(.906,dye)*.086 - step(dye,.132)*.117;
	vec2 uv = SCREEN_UV*2.-1.;
	float corner = smoothstep(.64,2.,dot(uv,uv));
	color *= 1. - .081*corner + (fiber-.61)*.046;
	COLOR = vec4(color,1.);
}
