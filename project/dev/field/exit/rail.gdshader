shader_type spatial;
render_mode unshaded, cull_disabled;

void fragment() {
	float s = UV.x;
	float h = UV.y;
	float dir = COLOR.g > .5 ? 1. : -1.;
	float fade = 1.-smoothstep(.04,.44,fwidth(s));
	float gap = abs(fract(s*.33)-.5);
	float panel = floor(COLOR.r*10.+.5);
	float haze = smoothstep(42.,148.,length(VERTEX));
	vec3 pink = vec3(1.84,.016,.27);
	vec3 gold = vec3(1.439,.368,.056);
	vec3 blue = vec3(.019,.007,.036);
	vec3 base = blue;
	if (panel < .5) {
		float arrow = abs(fract((s*dir+abs(h-.962)*.86)*.87)-.5);
		float edge = clamp(fwidth(arrow)*.69,.01,.25);
		float tip = 1.-smoothstep(.115-edge,.115+edge,arrow);
		float chevron = tip * step(.526,h) * step(h,1.414);
		base = mix(blue,pink,chevron*.97);
	} else if (panel < 1.5) {
		base = mix(vec3(.314,.087,.152),pink,smoothstep(.75,.861,h));
	} else if (panel < 2.5) {
		float lamp = step(.143,h)*step(h,.289)*(1.-smoothstep(.112,.129,gap));
		base += lamp*gold;
		base += vec3(.043,.008,.019)*smoothstep(.07,.22,h);
	} else if (panel > 3.5) {
		base = vec3(.24,.114,.174);
	}
	base *= 1.-.41*smoothstep(.47,.49,abs(fract(s/6.)-.5))*fade;
	ALBEDO = mix(base,vec3(.15,.021,.078),haze);
}
