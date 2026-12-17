shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float time;
instance uniform float mint = 0.;
varying vec3 local;
void vertex(){
	local = VERTEX;
}
void fragment() {
	vec3 c = COLOR.rgb;
	float sun = smoothstep(.82,.94,c.r);
	float lime = smoothstep(.8,.96,c.g);
	float lamp = min(lime,sun);
	float pulse = sin(time*4.+local.x*2.1+local.y);
	float glow = max(lime,sun)*(.72+.42*pulse);
	vec3 gold = vec3(1.,.48,.13);
	float candy = (1.-lime) * sun * step(.125,c.b);
	c = mix(c,vec3(.52,1.,.017),mint*candy);
	gold = mix(gold,vec3(.71,1.,.34),mint);
	vec3 ink = c*(.512 + .337*NORMAL.y + glow);
	ink += vec3(.082,.019,.032)*smoothstep(.29,.92,1.-dot(VIEW,NORMAL));
	ink += lamp*gold*(2.44+1.23*pulse);
	ALBEDO = mix(ink,vec3(.144,.032,.083),smoothstep(36.,163.,length(VERTEX)));
}
