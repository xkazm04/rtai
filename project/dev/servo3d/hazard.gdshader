shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform int attack;
uniform vec2 start;
uniform vec2 target;
uniform float reach;
uniform float fill_amount;
uniform float wave;
uniform float tick;
varying vec2 world;

float line(float d,float w){
	return 1.-smoothstep(w,w+max(.012,fwidth(d)),abs(d));
}

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

void fragment(){
	vec2 v = world - target;
	float d = length(v);
	float progress = clamp(fill_amount,0.,1.);
	float sweep = d-reach;
	float pulse = sin(tick*.37)*.5+.5;
	float extra = 0.;
	if (attack==1) {
		vec2 seg = target-start;
		vec2 q = world-start;
		float t = clamp(dot(q,seg)/max(dot(seg,seg),.01),0.,1.);
		d=length(q-t*seg);
		sweep = d-reach;
		float chevron = fract((t*length(seg)-d-tick*.09)*.59);
		extra = step(.79,chevron)*step(d,reach)*.6;
	} else if (attack==2) {
		sweep=d-wave;
		extra=line(sweep,.28)*.56;
	} else {
		float sector=fract(atan(v.x,v.y)*3.8197);
		extra=step(.49,sector)*line(sweep-.19,.063);
	}
	float front = line(sweep,.073);
	float dark = line(sweep,.142);
	float closing = line(d-reach*(1.-progress),.044)*step(float(attack),1.);
	float inside = step(sweep,0.) * step(float(attack),1.);
	float intensity = max(front,max(extra,closing));
	vec3 c = mix(vec3(1.,.112,.014),vec3(1.,.63,.092),progress*progress);
	c *= mix(.37,1.58,intensity);
	c = mix(c,vec3(.055,.007,.026),dark*(1.-front));
	c += vec3(1.,.95,.49)*line(sweep,.023);
	ALBEDO=c;
	ALPHA = max(max(intensity,dark),inside*(.16+.14*progress+.08*pulse));
}
