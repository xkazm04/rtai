shader_type spatial;
render_mode cull_disabled, unshaded;
uniform float time;
varying float side;

void vertex() {
	float id = float(INSTANCE_ID);
	float t = time * (1.1 + fract(id*.618)*1.62);
	float x = mod(id*3.93 + 4.7 - t*1.52, 43.) - 21.5;
	float z = 18. * sin(id * 19.4) + sin(id + t * .63);
	float uplift = sin(t*.75+id*4.68)*.5+.5;
	float air = pow(uplift, 2.) * (1.+3.*fract(id*.38));
	float ang = id*4.71 + t*1.76;
	float pitch = clamp(air*3.,0.,1.) * (ang + .8*sin(.88*t));
	vec3 p = VERTEX;
	p.y += .045 * sin(5.2*UV.y + ang);
	p.yz = mat2(vec2(cos(pitch),-sin(pitch)),vec2(sin(pitch),cos(pitch)))*p.yz;
	p.xz = mat2(vec2(cos(ang),-sin(ang)),vec2(sin(ang),cos(ang)))*p.xz;
	vec3 center = vec3(x,.095+air,z);
	VERTEX = center + p*smoothstep(1.45,3.8,distance(center,CAMERA_POSITION_WORLD));
	side = sin(pitch)*.5+.5;
}

void fragment() {
	vec3 paper = mix(vec3(.58,.29,.135),vec3(1.,.869,.519),side);
	float lines = step(.58,fract(UV.y*21.))*step(.08,UV.x)*step(UV.x,.82)*step(.29,UV.y);
	float stamp = step(.06,UV.y)*step(UV.y,.21)*step(abs(UV.x-.5),.41);
	ALBEDO = mix(paper,vec3(.11,.055,.064),clamp(lines*.77+stamp,0.,1.));
}
