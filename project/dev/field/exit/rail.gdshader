shader_type spatial;
render_mode cull_disabled, diffuse_burley;
void fragment() {
	float s = UV.x;
	float h = UV.y;
	float dir = COLOR.g > .5 ? 1. : -1.;
	float fade = 1.-smoothstep(.04,.44,fwidth(s));
	float gap = abs(fract(s*.22)-.5);
	float panel = floor(COLOR.r*10.+.5);
	vec3 plum = vec3(.031,.029,.043);
	vec3 gold = vec3(1.,.424,.112);
	vec3 amber = vec3(.75,.231,.059);
	vec3 teal = vec3(.13,.763,1.);
	vec3 pulse = mix(amber,teal,step(.32,sin(floor(s*.037)*3.721)));
	vec3 base = plum;
	vec3 glow = vec3(.0);
	if (panel < .5) {
		float arrow = abs(fract((s*dir+abs(h-.718)*.86)*.624)-.5);
		float edge = clamp(fwidth(arrow)*.69,.01,.25);
		float tip = 1.-smoothstep(.084-edge,.084+edge,arrow);
		float chevron = tip * step(.434,h) * step(h,1.052);
		glow = pulse*chevron*.98;
	} else if (panel < 1.5) {
		base = vec3(.236,.161,.112);
		glow = pulse*(smoothstep(.892,.961,h)*.311+.42*step(h,.0));
	} else if (panel < 2.5) {
		float lamp = step(.143,h)*step(h,.269)*(1.-smoothstep(.031,.041,gap));
		glow = lamp*gold*2.7;
		base += vec3(.043,.023,.019)*smoothstep(.07,.22,h);
	} else if (panel > 3.5) {
		base = vec3(.081,.091,.114);
	}
	base *= 1.-.41*smoothstep(.47,.49,abs(fract(s/6.)-.5))*fade;
	ALBEDO = base;
	ROUGHNESS = .387;
	METALLIC = .42;
	EMISSION = glow;
}
