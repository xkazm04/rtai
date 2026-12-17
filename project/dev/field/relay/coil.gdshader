shader_type spatial;
render_mode unshaded;
uniform float charge = 1.;
uniform float bank = 0.;
uniform float phase;
uniform float flash;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float edge = clamp(dot(NORMAL,VIEW),0.,1.);
	float shine = reflect(-VIEW, NORMAL).y;
	float hot = smoothstep(.06,.68,edge);
	float azimuth = atan(local.x,local.y);
	float travelling = phase * 4. + local.z * 36. - azimuth;
	float wave = .5 + .5 * sin(travelling);
	float spec = smoothstep(.69,.88,shine);
	vec3 cold = vec3(.0,.151,.208);
	vec3 cell = mix(vec3(.0,1.18,.989),vec3(1.63,.53,.003),bank);
	vec3 fill = mix(cold, cell, hot * (.72 + .28 * wave));
	fill += vec3(.337,.824,.974) * spec * (.43 + .537 * wave);
	fill += vec3(.52,.91,1.) * smoothstep(.898,.936,edge);
	fill = mix(vec3(.67,.021,.0)+vec3(.69,.069,.004)*hot,fill,smoothstep(.0,.1,charge));
	ALBEDO = fill * (.42 + .83 * charge) + flash * cell * (.216 + .927*wave);
}
