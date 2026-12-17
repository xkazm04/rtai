shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float charge=0.0;
uniform float unit=0.0;
uniform float panic=0.0;
uniform float crushed=0.0;
varying vec3 local;
varying vec3 object_normal;

float grain(vec3 p) {
	p=fract(p*vec3(.113,.097,.099));
	p+=dot(p,p.yzx+31.83);
	return fract((p.x+p.z)*p.y);
}

void vertex() {
	local=VERTEX;
	object_normal=NORMAL;
}

void fragment() {
	vec3 c=COLOR.rgb;
	vec3 nd=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
	float up=smoothstep(-.24,.71,nd.y);
	float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float trim=smoothstep(.35,.67,edge)*(1.-smoothstep(.76,.94,edge));
	float cut=1.-max(max(abs(object_normal.x),abs(object_normal.z)),abs(object_normal.y));
	float patch=grain(floor(local*vec3(7.,11.,12.)));
	float chip=grain(floor(local*vec3(57.,68.,75.)))*.57+grain(floor(local*vec3(28.,24.,16.)))*.43;
	float detail=1.-smoothstep(.009,.058,length(fwidth(local)));
	vec3 base=mix(c,vec3(.048,.038,.071),smoothstep(.883,.945,chip)*detail*.387);
	base*=.958+.075*patch*detail;
	base*=1.-.53*smoothstep(.89,.99,edge);
	float yellow=smoothstep(.22,.44,c.g-c.b)*(1.-smoothstep(.47,.78,c.g));
	vec3 bounce=mix(vec3(.238,.264,.478),vec3(.37,.442,.608),up);
	vec3 sky=mix(vec3(.018,.012,.018),vec3(.136,.161,.216),up);
	float lamp=step(.921,c.g);
	base=mix(base,vec3(.039,.015,.029),crushed*lamp);
	vec3 bulb=mix(c,c*vec3(1.,.75,.31),step(.88,c.r));
	bulb=mix(bulb,vec3(1.,.036,.008),panic);
	ALBEDO=base;
	EMISSION=base*bounce+vec3(.004,.006,.017)+yellow*vec3(.231,.159,.012);
	float orange=step(.766,c.r)*smoothstep(.056,.136,c.g)*(1.-smoothstep(.306,.412,c.g))*step(c.b,.064);
	EMISSION+=vec3(.469,.109,.002)*orange;
	if (unit < .001 && c.r - c.b > .33 && c.r - c.g > .253) {
		ALBEDO = vec3(dot(ALBEDO, vec3(.23,.68,.09)));
		EMISSION = vec3(dot(EMISSION, vec3(.24,.69,.07)));
	}
	EMISSION += unit * (base * .76 + vec3(.039 + .36 * trim) + .038 * nd.y);
	EMISSION+=sky*(.46*trim+.61*smoothstep(.026,.29,cut));
	EMISSION+=bulb*lamp*(4.2+charge)*(1.-crushed)+charge*.087*vec3(.09,.89,.82);
}

void light() {
	float nl=dot(NORMAL,LIGHT);
	float lower=smoothstep(-.46,-.202,nl);
	float key=smoothstep(.01,.108,nl);
	float sun=smoothstep(.562,.687,nl);
	float glint=smoothstep(.848,.945,dot(reflect(-LIGHT,NORMAL),VIEW));
	vec3 direct=vec3(1.0,.90,.745);
	DIFFUSE_LIGHT+=(lower*.222+key*.433+sun*.279)*direct*ATTENUATION;
	SPECULAR_LIGHT+=vec3(.22,.167,.142)*glint*ATTENUATION;
}
