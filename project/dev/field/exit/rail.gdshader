shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D steel : source_color, filter_linear_mipmap_anisotropic, repeat_enable;

float rivet(float s,float y) {
	vec2 p = vec2((fract(s*.625)-.5)*1.6,y);
	float r = length(p);
	return 1.-smoothstep(.021,.039+min(.17,fwidth(r)),r);
}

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
	vec2 uv = vec2(s*.243,h*.437);
	vec3 grain = texture(steel,uv).rgb;
	float wear = 1.-smoothstep(.226,.64,grain.r);
	float plate = smoothstep(.459,.483,abs(fract(s*.625)-.5));
	float chip = max(.0,wear-.43)*.226;
	vec3 base = plum;
	vec3 glow = vec3(.0);
	if (panel < .5) {
		float arrow = abs(fract((s*dir+abs(h-.718)*.86)*.624)-.5);
		float edge = clamp(fwidth(arrow)*.69,.01,.25);
		float tip = 1.-smoothstep(.084-edge,.084+edge,arrow);
		float chevron = tip * step(.434,h) * step(h,1.052);
		float rim = smoothstep(.271,.331,abs(h-.817));
		float side = 1.-smoothstep(.02,.07,abs(abs(h-.797)-.272));
		float fastener = rivet(s-.149,abs(h-.801)-.222);
		vec3 frame = vec3(.311,.212,.123)*side;
		base += frame + plate*vec3(.074,.042,.037) + vec3(.32)*fastener;
		glow = pulse*chevron*(1.09-.264*wear);
		glow += pulse*(side*.057+rim*.11)*fade;
	} else if (panel < 1.5) {
		base = vec3(.376,.246,.148)*(.61+grain);
		glow = pulse*(smoothstep(.892,.961,h)*.311+.42*step(h,.0));
	} else if (panel < 2.5) {
		float lamp = step(.143,h)*step(h,.269)*(1.-smoothstep(.031,.041,gap));
		float slot = step(.092,h)*step(h,.311)*(1.-smoothstep(.043,.051,gap));
		float seam = smoothstep(.454,.486,abs(fract(s*.444)-.5));
		float nut = rivet(s-.172,abs(h-.256)-.143);
		base = mix(plum,vec3(.16,.104,.09),max(slot,seam));
		base += nut*.467;
		glow = lamp*gold*2.7;
		base += vec3(.043,.023,.019)*smoothstep(.07,.22,h);
	} else if (panel > 3.5) {
		base = vec3(.081,.091,.114);
	}
	base *= 1.-.41*smoothstep(.47,.49,abs(fract(s/6.)-.5))*fade;
	ALBEDO = base*(.63+grain*.618)+vec3(.72,.464,.274)*chip;
	ROUGHNESS = .324+.251*wear;
	METALLIC = .42;
	EMISSION = glow+base*(.166+.186*fade);
}
