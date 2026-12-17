shader_type spatial;
render_mode unshaded;
varying vec3 world;
varying vec3 local;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	local = VERTEX;
}
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment() {
	vec2 cell = vec2((local.x+local.z)*.73,local.y*.516);
	vec2 edge = abs(fract(cell)-.5);
	float light = hash(floor(cell));
	vec3 steel = vec3(.013,.006,.02) + vec3(.009,.001,.012)*step(.3,edge.x);
	float block = step(edge.x,.371)*step(edge.y,.292);
	float diagonal = smoothstep(.684,.798,sin(world.x*.61+world.z*.41+world.y*.31));
	vec3 neon = mix(vec3(1.,.014,.21),vec3(1.,.413,.022),diagonal);
	float shade = .47+.42*sin(world.x*.07-world.z*.27+world.y*.57);
	steel += vec3(.13,.027,.063)*shade;
	steel += neon*(.34+.5*shade)*step(.44,edge.y)*step(.776,light);
	steel += neon*.26*step(.428,edge.x)*step(.63,light);
	vec3 window = mix(vec3(1.,.39,.126),vec3(.604,.839,1.),smoothstep(.84,.966,light));
	steel += window*block*step(.694,light)*(.22+.39*light);
	steel += vec3(1.,.05,.273)*step(.477,edge.x)*step(.96,hash(vec2(floor(cell.x),1.)));
	vec3 haze = mix(vec3(.115,.029,.094),vec3(.029,.012,.064),smoothstep(9.,42.,world.y));
	ALBEDO = mix(steel,haze,smoothstep(15.,186.,length(VERTEX)));
}
