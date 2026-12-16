shader_type canvas_item;
render_mode unshaded;
uniform sampler2D plate : hint_screen_texture, repeat_disable, filter_linear;

float dust(vec2 p) {
	vec3 v = fract(p.xyx*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float luma(vec3 c) {
	return dot(c,vec3(.31,.52,.17));
}
void fragment() {
	vec2 p = FRAGCOORD.xy;
	float grain = dust(p)-.5;
	float fibre = dust(floor(p*vec2(.29,.93)))-.5;
	float slub = dust(floor(p*.45))-.5;
	vec2 uv = SCREEN_UV+(.41*grain+.31*fibre)*SCREEN_PIXEL_SIZE;
	vec3 c = texture(plate,uv).rgb;
	vec2 dx = vec2(SCREEN_PIXEL_SIZE.x,0.)*1.05;
	vec2 dy = vec2(0.,SCREEN_PIXEL_SIZE.y)*1.05;
	float l = luma(c);
	float edge = max(abs(l-luma(texture(plate,uv+dx).rgb)),abs(l-luma(texture(plate,uv+dy).rgb)));
	float warp = .71*sin(p.x*.037)+.92*sin(p.y*.025)+.62*grain;
	float hatch = sin(p.x*1.08+p.y*1.44+warp);
	float cross = sin(p.x*.87-p.y*1.16-warp);
	float tone = l+.041*grain+.02*fibre-.39*edge;
	float area = smoothstep(.072,.71,tone);
	float white = smoothstep(.28,.49,tone+.21*hatch);
	area = mix(area,white,.71);
	area *= .53+.47*smoothstep(.096,.19,tone+.095*cross);
	vec3 paper = vec3(1.,.887,.739)*(.983+.074*fibre+.048*grain);
	vec3 soot = vec3(.107,.088,.085)*(.98+.4*grain);
	vec3 out_c = mix(soot,paper,area);
	float soul = smoothstep(.12,.34,min(c.g,c.b)-c.r);
	float spot = smoothstep(.07,.31,c.r-c.b);
	float amber = smoothstep(.19,.39,c.g-c.b);
	vec3 ink = mix(vec3(1.,.347,.045),vec3(1.,.755,.296),amber);
	out_c = mix(out_c,ink*(.65+.37*area+.049*fibre),spot);
	out_c = mix(out_c,vec3(.047,.92,.82)*(.26+.78*area),soul);
	float flake = smoothstep(.825,.945,abs(grain+slub));
	out_c = mix(out_c,mix(paper,soot,area),flake*.42);
	COLOR = vec4(out_c,1.);
}
