shader_type spatial;
render_mode unshaded;
uniform float charge = 1.;
uniform float bank = 0.;
uniform float phase;
uniform float flash;
varying vec3 local;
void vertex() { local=VERTEX; }

void fragment() {
	float edge=max(0.,dot(NORMAL,VIEW));
	float hot=smoothstep(.15,.83,edge);
	float wave=local.y*105.+phase*2.+atan(local.x,local.z)*2.;
	float bands=sin(wave)*.5+.5;
	float arc=smoothstep(.73,.979,bands);
	vec3 fill=mix(vec3(.0,.13,.224),vec3(.0,1.38,1.32),hot);
	fill=mix(fill,vec3(1.7,.39,.01)+vec3(1.7,.98,.12)*hot,bank);
	fill+=vec3(.61,.97,1.)*arc*.73;
	fill+=vec3(1.37,1.61,1.73)*smoothstep(.86,.917,edge);
	fill=mix(vec3(1.,.04,.003)+vec3(1.09,.22,.036)*hot+vec3(.63,.19,.021)*arc,fill,smoothstep(.0,.1,charge));
	ALBEDO=fill*(.39+.74*charge)+flash*mix(vec3(.43,1.51,1.13),vec3(1.21,.66,.03),bank);
}
