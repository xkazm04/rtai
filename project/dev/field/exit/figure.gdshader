shader_type spatial;
render_mode unshaded;
varying vec3 world;
varying float identity;
uniform float time;
uniform bool cheering;
void vertex() {
	identity = fract(sin(dot(MODEL_MATRIX[3].xz,vec2(.781,.991)))*1367.);
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	if(cheering) {
		float beat = time*(5.46+identity*4.76) + MODEL_MATRIX[3].z*2.7;
		float wave = smoothstep(.33,.56,abs(VERTEX.x)) * smoothstep(1.24,1.51,VERTEX.y);
		VERTEX.y += wave*sin(beat+VERTEX.x)*.146;
		VERTEX.x += wave*cos(beat*.821)*.151;
		VERTEX.x += .093 * VERTEX.y * sin(beat);
		VERTEX.y += .127 * max(0.,cos(beat));
	}
}
void fragment() {
	vec3 base = COLOR.rgb;
	float key = dot(NORMAL, normalize(vec3(-.57,.82,.59)));
	float grazing = 1.-max(0.,dot(NORMAL,VIEW));
	vec3 pink = vec3(1.,.049,.255);
	vec3 gold = vec3(1.,.447,.131);
	vec3 hue = mix(pink,gold,smoothstep(-.2,.72,NORMAL.x));
	float rim = smoothstep(.44,.74,grazing);
	vec3 fill = vec3(.45,.24,.373) + vec3(.89,.811,.51)*smoothstep(-.19,.44,key);
	vec3 color = base*fill+hue*(.056+.44*rim);
	color += hue*pow(max(0.,key),9.)*.18;
	color *= 1.-smoothstep(.84,.966,grazing)*.79;
	if(cheering){
		vec3 light = mix(vec3(1.,.539,.489),vec3(.523,.596,1.),identity);
		color *= light*(.931+.19*sin(world.z));
	}
	ALBEDO = mix(color,vec3(.143,.019,.054),smoothstep(27.,89.,length(VERTEX)));
}
