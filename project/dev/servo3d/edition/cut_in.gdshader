shader_type canvas_item;
render_mode unshaded;
uniform bool worker;
uniform float beat;
const vec3 INK = vec3(.082, .086, .176);
const vec3 IVORY = vec3(1.,.951,.839);

void fragment(){
	vec2 p = worker ? UV : 1.-UV;
	float x = p.x;
	float y = p.y;
	float border = min(min(y-.186+.177*x, .989-.20*x-y), 1.-x-.34*y);
	float edge = smoothstep(.003,.008,border);
	vec2 gaze = vec2(.452,.44);
	vec2 pos = (UV-.5)/(1. + beat*.055)+.5;
	vec2 target = worker ? gaze : vec2(.473,.437);
	vec2 ray = (pos-target)*vec2(1.6,1.);
	float a = atan(ray.y,ray.x);
	float speed = cos(a*47.+1.2*sin(17.*a)+.55*cos(31.*a));
	float slash = smoothstep(.85,1.,speed+.15*sin(32.*a))*smoothstep(.19,.62,length(ray));
	vec3 base = worker ? vec3(.105,.792,.758) : vec3(1.,.195,.172);
	float screen = 1.-smoothstep(.22,.37,length(fract(FRAGCOORD.xy/5.)-.5));
	vec3 back = mix(base, INK, .28*screen+.26*slash);
	back = mix(back,IVORY, smoothstep(.76,.97,cos(19.*a+.33))*slash);
	vec4 face = texture(TEXTURE,pos);
	vec3 detail = clamp((face.rgb - .4) * 1.15 + .43, vec3(0.), vec3(1.));
	vec3 rgb = mix(back, detail, face.a);
	rgb = mix(INK,rgb,smoothstep(.058,.065,border));
	rgb = mix(IVORY,rgb,smoothstep(.039,.045,border));
	rgb = mix(INK,rgb,smoothstep(.018,.022,border));
	COLOR = vec4(rgb,edge);
}
