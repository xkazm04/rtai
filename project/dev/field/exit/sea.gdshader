shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float time = 0.;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float seed(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void fragment() {
	vec2 p = world.xz;
	float d = length(VERTEX);
	float wave = sin(p.x*.22 + p.y*.059 + time*.55);
	wave += sin(p.y*.54+p.x*.081 - time*.44);
	wave += cos(p.y*.13+p.x*.148);
	float t = smoothstep(-1.6,1.3,wave);
	vec3 teal = vec3(.015,.698,.748);
	vec3 blue = vec3(.012,.242,.627);
	vec3 deep = vec3(.025,.205,.664);
	vec3 water = mix(blue,teal,.16+t*.46);
	water = mix(water,deep,smoothstep(37.,155.,d)*.52);
	vec2 ripple = vec2(p.x*.38+time*.52+wave,p.y*3.+wave*.47);
	float wind = seed(floor(ripple));
	float shine = smoothstep(.967,1.,wind)*smoothstep(.07,.25,fract(ripple.x));
	water += vec3(.91,.97,.94)*shine*(1.-smoothstep(74.,174.,d));
	water += vec3(.15,.43,.48)*smoothstep(2.4,2.95,wave);
	ALBEDO = mix(water,vec3(.243,.582,.915),smoothstep(104.,375.,d));
}
