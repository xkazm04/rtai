shader_type spatial;
render_mode unshaded;
uniform float charge;
uniform float bank = 0.;
uniform float phase;
uniform float flash;
varying vec3 local;
void vertex() { local = VERTEX; }
void fragment() {
	float edge = max(0.,dot(NORMAL,VIEW));
	float angle = dot(NORMAL,vec3(-.2,.82,.16));
	float hot = smoothstep(.34,.98,edge);
	float core = smoothstep(.58,.82,COLOR.g);
	float curl = fract((local.z+.22)*8.+phase);
	vec3 aqua = vec3(.034,1.16,.94);
	vec3 shell = mix(vec3(.003,.052,.092),vec3(.006,.273,.266),edge);
	vec3 tube = mix(vec3(.009,.405,.41),aqua,hot);
	tube += vec3(.61,.97,1.)*smoothstep(.59,.68,angle)*.83;
	tube += vec3(.04,.34,.43)*smoothstep(.74,.99,curl);
	shell += vec3(.013,.083,.061)*hot;
	tube = mix(tube, vec3(1.7,.39,.01)+vec3(1.7,.98,.12)*hot, bank);
	ALBEDO = mix(shell,tube*(.28+charge*.76),core)+flash*mix(vec3(.14,1.15,.85),vec3(1.21,.66,.03),bank);
}
