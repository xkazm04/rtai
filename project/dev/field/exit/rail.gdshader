shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
varying float fog;

// UV.x is distance along the track, UV.y is height over the deck.
// Vertex red selects the profile, green carries the corner direction.
void fragment() {
	float s = UV.x;
	float h = UV.y;
	float dir = COLOR.g > .5 ? 1. : -1.;
	float fade = 1.-smoothstep(.04,.44,fwidth(s));
	float seam = smoothstep(.47,.49,abs(fract(s/6.)-.5));
	float gap = abs(fract(s*.33)-.5);
	float panel = floor(COLOR.r*10.+.5);
	float bolt = length(vec2((gap-.39)*3.,abs(h-.84)-.57));
	float haze = smoothstep(25.,245.,length(VERTEX));
	float gleam = 0.;
	vec3 gold = vec3(1.,.51,.013);
	vec3 cream = vec3(.83,.795,.844);
	vec3 blue = vec3(.106,.133,.216);
	vec3 base = cream;
	if (panel < .5) {
		base = mix(blue,vec3(.155,.203,.31),smoothstep(.28,1.51,h));
		float arrow = abs(fract((s*dir+abs(h-.962)*.86)*.87)-.5);
		float edge = clamp(fwidth(arrow)*.69,.01,.25);
		float tip = 1.-smoothstep(.115-edge,.115+edge,arrow);
		float chevron = tip * step(.526,h) * step(h,1.414);
		base = mix(base, gold, chevron*.97);
		base *= 1.-.7*(1.-smoothstep(.028,.041,bolt))*fade;
	} else if (panel < 1.5) {
		base = gold;
		base *= mix(.64,1.,smoothstep(.68,.75,h));
	} else if (panel < 2.5) {
		base = mix(blue,cream,smoothstep(.02,.39,h));
		float light = step(.137,h) * step(h,.271) * (1.-smoothstep(.124,.147,gap));
		float rim = step(.102,h) * step(h,.302) * (1.-smoothstep(.151,.167,gap));
		base = mix(base,vec3(.04,.063,.149),rim);
		gleam = light;
		gleam += .169 * (1. - smoothstep(.024,.218,abs(.206-h))) * (1.-smoothstep(.128,.25,gap));
	} else if (panel < 3.5) {
		base = vec3(.108,.14,.212);
	} else if (panel < 4.5) {
		base = vec3(.695,.654,.71);
	}
	float lip = 1.-smoothstep(.011,.026,abs(h-.367));
	base *= 1.-.38*seam*fade-.34*lip;
	float facet = .5+.5*cos(s*.217);
	base *= .922 + .078*facet;
	fog = haze*.89;
	ALBEDO = base;
	EMISSION = mix(base*vec3(.386,.469,.674),vec3(.385,.544,.81),fog);
	EMISSION += vec3(.41,3.8,2.15)*gleam*(1.-fog);
}

void light() {
	DIFFUSE_LIGHT += (1. - fog) * ATTENUATION * vec3(.731,.576,.397);
}
