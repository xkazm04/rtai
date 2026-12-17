shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform float damage;
uniform float pulse;
uniform bool ionized;
varying vec3 local;

float freckles(vec2 p) {
	vec3 q=fract(vec3(p.xyx)*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void vertex() {
	local=VERTEX;
}

void fragment() {
	vec3 c=COLOR.rgb;
	vec3 n=normalize(NORMAL);
	float metal=1.-smoothstep(.2,.82,c.r);
	float key=dot(n,normalize(vec3(-.69,.75,.44)));
	float lamp=step(.93,c.g);
	vec2 p=(local.xy+local.z*vec2(.73,.41))*312.;
	float speck=freckles(floor(p));
	float stain=freckles(floor(p*.47+speck*.21));
	float wear=smoothstep(.868,.99,speck*.52+stain*.48);
	float score=freckles(floor(vec2(p.x*.36,(p.y+p.x*.173)*1.6)));
	wear=max(wear,smoothstep(.979,.999,score)*.62);
	vec3 chip=mix(vec3(.24,.079,.031),vec3(.409,.471,.55),metal);
	vec3 base=mix(c,chip,wear*.58);
	float rim=1.-max(0.,dot(n,VIEW));
	float fill=smoothstep(-.58,.12,n.y);
	float line=smoothstep(.15,.23,key);
	float up=smoothstep(.56,.64,key);
	float sky=clamp(.371+.34*fill+.24*line+.17*up,0.,1.15);
	vec3 cold=vec3(.68,.76,1.02);
	vec3 hot=vec3(1.,.959,.86);
	vec3 light=mix(cold,hot,clamp(.23+.59*line+.19*fill,0.,1.));
	vec3 shade=base*sky*light;
	float bounce=smoothstep(.36,.86,rim)*smoothstep(-.09,.45,n.y);
	float edgelight=smoothstep(.57,.63,rim)*(1.-smoothstep(.661,.81,rim));
	float flash=dot(reflect(-VIEW,n),normalize(vec3(-.26,.878,.36)));
	float spec=smoothstep(.827,.91,flash)*.146+smoothstep(.959,.99,flash)*.69;
	float slant=reflect(-VIEW,n).x+.51*reflect(-VIEW,n).y;
	float stripe=1.-smoothstep(.032,.21,abs(slant-.469));
	shade+=spec*hot+vec3(.39,.65,.92)*stripe*(.09+.117*metal);
	shade+=vec3(.061,.108,.192)*bounce+edgelight*vec3(.047,.054,.072);
	shade*=1.-.52*smoothstep(.82,.99,rim);
	float hit=.036+.172*max(0.,dot(n,normalize(vec3(-.13,.77,-.32)-VERTEX)));
	shade+=hit*pulse*(ionized?vec3(1.,.57,.039):vec3(.023,.87,1.));
	shade+=vec3(.81,.057,.006)*damage*(.71*rim+.182);
	vec3 window=mix(c,c*vec3(1.13,.77,.39),step(.88,c.r));
	ALBEDO=shade+window*lamp*1.25;
}
