shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float charge = .8;
uniform float damage = 0.;
uniform float rush = 0.;
uniform float bank = 0.;
uniform float scan = 0.;

float rect(vec2 p, vec2 size) {
	vec2 d=abs(p)-size;
	return 1.0-smoothstep(-.008,.012,max(d.x,d.y));
}

float digit(vec2 p,int value) {
	// Seven light strips, indexed clockwise from the cap with the waist last.
	const int bits[10]=int[10](63,6,91,79,102,109,125,7,127,111);
	int code=bits[clamp(value,0,9)];
	float sum=0.;
	for(int i=0;i<7;i++) {
		vec2 seg;
		if (i%3==0) {
			float h=i==0?.45:(i==3?-.45:0.);
			seg=abs(p-vec2(0.,h)).xy;
		} else {
			seg=abs(p-vec2(i<3?.247:-.247,i==1||i==5?.225:-.225)).yx;
		}
		float d=max(seg.y-.074,seg.x+seg.y-.212);
		sum+=float((code>>i)&1)*(1.-smoothstep(-.011,.012,d));
	}
	return min(sum,1.);
}

void fragment() {
	vec2 p=(UV-.5)*vec2(2.84,-2.);
	float q=floor(charge*10.+.5);
	vec3 teal=mix(vec3(.032,1.88,1.42),vec3(2.5,1.02,.051),bank);
	teal=mix(teal,vec3(2.,.105,.014),max(damage,1.-step(2.1,q)));
	float shine=1.-smoothstep(.028,.71,abs(p.x+p.y*.63+1.23));
	vec3 bg=mix(vec3(.002,.006,.02),vec3(.012,.036,.089),.5+.5*p.y);
	bg+=teal*(.051*shine+.02)+vec3(.027,.063,.071)*shine;
	float u=fract((p.x+1.165)/.233);
	float step_id=floor((p.x+1.165)/.233);
	float marks=rect(vec2(u-.5,p.y+.697),vec2(.411,.129))*step(0.,step_id)*(1.-step(10.,step_id));
	float lit=mix(.073,.93,1.-step(q,step_id));
	p.x-=.153*p.y;
	vec2 s=p-vec2(.377,.144);
	float label=digit(s+vec2(.361,0.),int(q*.1))+digit(s-vec2(.361,0.),int(mod(q,10.)));
	float emblem=0.;
	for(int i=0;i<2;i++) {
		vec2 a=p-vec2(-.76,.144);
		a*=i==0?1.:-1.;
		emblem+=rect(vec2(a.x-.47*a.y+.087,a.y-.246),vec2(.153,.25))*(1.-smoothstep(.211,.573,a.y));
	}
	float flicker=1.-.061*cos((p.y+scan)*93.);
	ALBEDO=bg+teal*flicker*(emblem*.79+label+lit*marks)+rush*vec3(.063,.21,.23);
}
