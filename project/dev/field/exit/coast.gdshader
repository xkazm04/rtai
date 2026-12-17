shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float time;
instance uniform float mint = 0.;
varying vec3 local;
void vertex() {
	local = VERTEX;
}
void fragment() {
	vec3 c = COLOR.rgb;
	float hot = smoothstep(.805,.949,c.r);
	float lime = smoothstep(.71,.95,c.g);
	float lamp = min(lime,hot);
	float pulse = sin(time*3.1+local.x*2.1+local.y);
	float warm = hot * step(.124,c.b) * (1.-lime);
	float garland = max(hot,lime);
	float glow = garland * (.384+.154*pulse);
	vec3 gold = vec3(1.,.61,.228);
	vec3 edge = vec3(.092,.618,.867);
	vec3 paint = mix(c,edge,mint*warm);
	gold = mix(gold,vec3(.564,1.,.893),mint*.816);
	float flicker = .57+.23*sin(time*1.91+local.y*1.31+local.x);
	float lamp_back = step(.641,c.g)*step(.427,c.b)*(1.-hot);
	float red = step(.961,c.r)*(1.-step(.095,c.g))*(1.-step(.104,c.b));
	float paper = red * (.261+1.153*max(0.,dot(NORMAL,VIEW)));
	vec3 amber = mix(vec3(1.,.167,.044),vec3(.624,.048,.045),flicker);
	vec3 ink = paint*glow + lamp*gold*(1.583+.61*pulse);
	ink += edge*lamp_back*flicker*1.51+amber*paper*.749;
	if(UV2.x>16.5){
		float silk = sin((UV.y-.5)*3.121);
		float rib = abs(fract(silk*4.85+.5)-.5);
		float softness = .06+min(.217,fwidth(rib));
		float cord = 1.-smoothstep(.0,softness,rib);
		float core = smoothstep(.032,.784,dot(NORMAL,VIEW));
		float hot_zone = (1.-.84*abs(silk))*core;
		float grain = .5+.5*cos(UV.x*62.83185);
		vec3 inside = mix(vec3(1.,.112,.022),vec3(.317,.017,.024),mint);
		ink = inside*(.343+1.69*hot_zone+.083*grain);
		ink += vec3(1.,.624,.278)*smoothstep(.62,.95,hot_zone)*.443;
		ink *= 1.-cord*.559;
		paint *= .471-.263*cord;
	}
	ALBEDO = paint*mix(.817,.446,garland);
	ROUGHNESS = .479;
	METALLIC = .361*(1.-garland);
	EMISSION = ink*(1.-.47*smoothstep(36.,163.,length(VERTEX)));
}
