shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float seconds = 0.;
instance uniform float hoist = 0.;
varying float fog;
varying vec3 local;

void vertex() {
	// Move the painted block and the lower two cable ends together.
	if (hoist > .5 && VERTEX.y > 3.65 && VERTEX.y < 5.85 && (COLOR.r < .08 || COLOR.g > .4)) {
		float beat = seconds*.84 + dot(sign(VERTEX.xz),vec2(1.2,.69));
		VERTEX.y += .76 * sin(beat);
	}
	local = VERTEX;
}

float flecks(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

void fragment() {
	vec2 p = vec2(local.x+local.z,local.y);
	float age = flecks(floor(p*vec2(4.,14.)))*.48 + flecks(floor(p*16.))*.52;
	float wear = smoothstep(.85,.89,age) * (1.-smoothstep(.043,.13,length(fwidth(p))));
	float fade = .92 + .08 * sin(local.y*.39) + age * .052;
	float base_ao = smoothstep(-.2,.9,local.y);
	vec3 base = mix(COLOR.rgb,vec3(.18,.085,.028),wear*.29)*fade*(.41+base_ao*.59);
	fog = smoothstep(29.,145.,length(VERTEX))*.72;
	vec3 rim = vec3(.05,.07,.092)*step(.75,1.-dot(NORMAL,VIEW));
	vec3 shade = (base * vec3(.298,.324,.49) + vec3(.012,.025,.054)) + rim;
	float gold = smoothstep(.26,.64,base.r-base.b);
	shade += vec3(.248,.161,.014)*gold;
	ALBEDO = base;
	float window = smoothstep(.22,.31,base.b) * (1.-smoothstep(.03,.07,base.r));
	shade += vec3(.01,.105,.157) * window * smoothstep(.05,.81,fract(local.y*.44));
	float beacon = step(.64,base.r) * (1.-step(.16,base.g)) * step(12.,local.y);
	EMISSION = mix(shade, vec3(.175,.344,.599),fog);
	EMISSION += beacon * vec3(1.3,.16,.03) * smoothstep(.71,.95,cos(seconds*4.1));
}

void light() {
	float sun = smoothstep(-.07,.05,dot(NORMAL,LIGHT));
	float sky = smoothstep(.44,.55,dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT += ATTENUATION*(sun*.51+sky*.27)*vec3(1.,.96,.87)*(1.-fog);
}
