shader_type canvas_item;
render_mode unshaded;
uniform bool worker;
uniform float beat;
const vec3 INK = vec3(.128,.098,.082);
const vec3 IVORY = vec3(1.,.899,.739);

float fleck(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment() {
	vec2 p = worker ? UV : 1.-UV;
	float x = p.x;
	float y = p.y;
	float noise = fleck(floor(FRAGCOORD.xy));
	float grit = fleck(floor(FRAGCOORD.xy*.45));
	float cut = smoothstep(.16,.88,sin(dot(FRAGCOORD.xy,vec2(.73,1.58))+grit));
	float border = min(min(y-.186+.177*x, .989-.20*x-y), 1.-x-.34*y);
	border += .009*(noise-.5) + .008*(grit-.5) + .0014*sin(y*31.);
	float edge = smoothstep(.003,.008,border);
	vec2 pos = (UV-.5)/(1. + beat*.055)+.5;
	vec2 target = worker ? vec2(.452,.44) : vec2(.473,.437);
	vec2 ray = (pos-target)*vec2(1.6,1.);
	float a = atan(ray.y,ray.x);
	float speed = cos(a*47.+1.2*sin(17.*a)+.55*cos(31.*a));
	float slash = smoothstep(.66,1.,speed+.15*sin(32.*a))*smoothstep(.19,.62,length(ray));
	vec3 base = worker ? vec3(.33,.9,.808) : vec3(1.,.55,.105);
	vec3 back = mix(IVORY, INK, slash+.18*cut);
	back = mix(back, base, smoothstep(.3,.89,cos(19.*a+.33))*slash);
	vec4 face = texture(TEXTURE,pos);
	vec3 detail = clamp((face.rgb - .4) * 1.15 + .43, vec3(0.), vec3(1.));
	vec3 rgb = mix(back,detail,face.a);
	rgb = mix(INK,rgb,smoothstep(.058,.065,border));
	rgb = mix(IVORY,rgb,smoothstep(.039,.045,border));
	rgb = mix(INK,rgb,smoothstep(.018,.022,border));
	COLOR = vec4(rgb+.13*(noise-.5)+.07*(grit-.5),edge);
}
