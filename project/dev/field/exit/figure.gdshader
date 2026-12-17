shader_type spatial;
render_mode cull_disabled;
varying float identity;
uniform float time;
uniform bool cheering;
uniform bool stands;
void vertex() {
	identity = fract(sin(dot(MODEL_MATRIX[3].xz,vec2(.781,.991)))*1367.);
	if(cheering) {
		float beat = time*(3.46+identity*4.76) + MODEL_MATRIX[3].z*2.7;
		float wave = smoothstep(.33,.56,abs(VERTEX.x)) * smoothstep(1.24,1.51,VERTEX.y);
		float y = VERTEX.y;
		VERTEX.y += wave*sin(beat+VERTEX.x)*.104;
		VERTEX.z += wave*cos(beat*.821)*.155;
		VERTEX.x += .048 * y * sin(beat);
		VERTEX.y += smoothstep(.49,1.42,y)*.117*max(0.,cos(beat));
	}
}
void fragment() {
	vec3 base = COLOR.rgb;
	float material = round(UV2.x);
	float key = dot(NORMAL, normalize(vec3(-.57,.82,.59)));
	float grazing = 1.-max(0.,dot(NORMAL,VIEW));
	vec3 rose = vec3(.96,.106,.254);
	vec3 gold = vec3(1.,.51,.157);
	vec3 ice = vec3(.148,.612,1.);
	vec3 hue = mix(rose,gold,smoothstep(-.2,.72,NORMAL.x));
	float rim = smoothstep(.37,.84,grazing);
	float glow = material==4. ? 1.43 : .0;
	float gloss = material==2. || material==3. ? .243 : .539;
	float energy = stands ? .36 : 1.23;
	vec3 fill = base * energy;
	vec3 edge = hue*(.159*pow(max(0.,key),6.)+.374*rim);
	if(stands){
		float chance = .5+.5*sin(identity*23.);
		vec3 back = mix(gold,ice,chance);
		fill *= mix(vec3(1.,.428,.372),vec3(.613,.86,1.),identity);
		edge = back*(.018+.213*rim)*(.53+.33*chance)*smoothstep(.028,.72,NORMAL.y+.325);
	}
	ALBEDO = fill;
	EMISSION = edge + base * glow + fill * (stands ? .05 : .303);
	ROUGHNESS = gloss;
	METALLIC = material == 2. ? .83 : .0;
}
