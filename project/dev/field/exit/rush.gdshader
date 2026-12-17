shader_type canvas_item;
render_mode unshaded;
uniform float surge = .0;
uniform float sweep = .0;
float line(float angle,float radius,float count) {
	float k = floor(angle*count);
	float level = fract(sin(k*138.713)*813.917);
	float age = fract(sweep*1.74 + k*.181);
	float start = .95 - level*.227 + age*.29;
	float halfwidth = max(radius-start,0.)*(.041+level*.24);
	float ray = 1.-smoothstep(halfwidth,halfwidth+.04,abs(fract(angle*count)-.5));
	float fade = smoothstep(.03,.16,age)*(1.-smoothstep(.76,1.,age));
	return ray * fade * smoothstep(start,start+.15,radius);
}
void fragment() {
	vec2 p = (UV-.5)*2.;
	float angle = atan(p.y,p.x)/TAU;
	float r = length(p);
	float vignette = smoothstep(.617,1.46,r)*.292;
	float weight = line(angle,r,127.)*.661+line(angle+.21,r,54.)*.749;
	float light = surge*weight*smoothstep(.57,1.39,r);
	float combined = vignette + light;
	vec3 ink = mix(vec3(.008,.015,.037),vec3(.813,.906,1.),light/max(.001,combined));
	COLOR = vec4(ink,combined);
}
