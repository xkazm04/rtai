shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform int attack;
uniform vec2 start;
uniform vec2 target;
uniform float reach;
uniform float fill_amount;
uniform float wave;
uniform float tick;
uniform vec2 axis;
uniform vec2 first;
uniform vec2 third;
uniform vec2 cadence;
uniform float arc;
uniform float arm;
uniform float stop_at;
uniform bool live;
varying vec2 world;

float line(float d,float w){
	return 1.-smoothstep(w,w+max(.012,fwidth(d)),abs(d));
}

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

vec2 local_point(vec2 p) {
	vec2 v = p-start;
	return vec2(dot(v,vec2(axis.y,-axis.x)), dot(v,axis));
}

float chevrons(float path,float offset) {
	return step(.78, fract((path-abs(offset)*.72-tick*.083)*.82));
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
		sweep=abs(d-wave)-reach;
		extra=line(d-wave,.23)*.75;
	} else if (attack==3) {
		// Find the nearest parcel that has not landed. Each mark keeps its own clock.
		vec3 gaps = vec3(length(world-first), d, length(world-third));
		vec3 eta = cadence.x + cadence.y * vec3(0.,1.,2.);
		gaps += step(eta,vec3(-.5))*100.;
		int slot = gaps.x < gaps.y ? 0 : 1;
		if (gaps.z < gaps[slot]) { slot = 2; }
		d = gaps[slot];
		sweep = d-reach;
		progress = 1.-clamp(eta[slot]/(3.*cadence.y),0.,1.);
		extra = max(line(d-reach*(1.-progress),.061),
			line(sweep-.19,.06)*step(.38,fract((world.x-world.y)*2.)));
	} else if (attack==4) {
		vec2 q = local_point(world);
		vec2 tip = local_point(first);
		float a = atan(q.x,q.y+.00001)*sign(arc);
		float end = atan(tip.x,tip.y)*sign(arc);
		float t = clamp(a,-abs(arc),end)*sign(arc);
		sweep = distance(q,vec2(sin(t),cos(t))*arm)-reach;
		extra = chevrons(-a*arm,length(q)-arm)*.59;
		if (live) { extra = max(extra,line(distance(q,tip)-reach,.055)); }
		extra *= step(sweep,0.);
	} else if (attack==5) {
		vec2 q = local_point(world);
		vec2 tip = local_point(q.x < 0. ? third : first);
		tip.x = abs(tip.x);
		q = vec2(abs(q.x), q.y-tip.y);
		float x = clamp(q.x,stop_at,max(stop_at,tip.x));
		sweep = length(q-vec2(x,0.))-reach;
		extra = chevrons(-q.x,q.y)*.65*step(sweep,0.);
	} else if (attack==6) {
		vec2 q = local_point(world);
		sweep = max(abs(q.x)-reach,max(stop_at-q.y,q.y-distance(first,start)));
		extra = chevrons(q.y,q.x)*.59*step(sweep,0.);
	} else if (attack==7) {
		vec2 q = local_point(world);
		vec2 wing = vec2(sin(arc), cos(arc));
		vec2 ends = vec2(length(first-start), length(third-start));
		vec2 center = vec2(0., clamp(q.y, ends.x, ends.y));
		q.x = abs(q.x);
		vec2 port = vec2(stop_at,0.);
		vec2 outer = port + wing*clamp(dot(q-port,wing), ends.x, ends.y);
		d = min(distance(q,center),distance(q,outer));
		sweep = d-reach;
		extra = chevrons(q.y,d)*.58*step(sweep,0.);
	} else {
		float sector=fract(atan(v.x,v.y)*3.8197);
		extra=step(.49,sector)*line(sweep-.19,.063);
	}
	float front = line(sweep,.073);
	float dark = line(sweep,.142);
	float closing = line(d-reach*(1.-progress),.044)*step(float(attack),1.);
	float inside = step(sweep,0.);
	float intensity = max(front,max(extra,closing));
	vec3 c = mix(vec3(1.,.112,.014),vec3(1.,.63,.092),progress*progress);
	c *= mix(.37,1.58,intensity);
	c = mix(c,vec3(.055,.007,.026),dark*(1.-front));
	c += vec3(1.,.95,.49)*line(sweep,.023);
	ALBEDO=c;
	ALPHA = max(max(intensity,dark),inside*(.16+.14*progress+.08*pulse));
}
