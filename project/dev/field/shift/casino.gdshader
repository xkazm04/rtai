shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform sampler2D silk : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 loc;

float grain(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void vertex(){
	loc=VERTEX;
}

void fragment(){
	vec3 c=COLOR.rgb;
	vec3 norm=mat3(INV_VIEW_MATRIX)*NORMAL;
	vec2 p=loc.xy+loc.z*vec2(.21,.41);
	float n=grain(floor(p*87.))*.61+grain(floor(p*33.))*.39;
	float wear=smoothstep(.761,.953,n)*(1.-smoothstep(.004,.03,length(fwidth(p))));
	vec3 base=c*(.758+.462*n)+vec3(.172,.08,.037)*wear;
	float cloth=step(c.g,.036)*step(c.r,c.b*1.04)*step(.083,c.b)*step(.051,c.r);
	vec3 motifs=texture(silk,(loc.xy+loc.z*vec2(.41,.69))*.463).rgb;
	base=mix(base,vec3(.079,.012,.124)+motifs*vec3(.62,.54,.29),cloth);
	float edge=1.-max(dot(NORMAL,VIEW),0.);
	float gilt=step(.24,c.r-c.b)*step(.37,c.r);
	float rim=smoothstep(.44,.77,edge)*(1.-smoothstep(.77,1.,edge));
	vec3 bounce=mix(vec3(.045,.72,.69),vec3(.89,.188,.55),smoothstep(-.4,.8,norm.y));
	float afterglow=smoothstep(.31,.91,-norm.y);
	float glow=step(.876,c.g)*(1.-step(.715,c.b)*step(.76,c.r));
	float hatch=grain(floor(p*vec2(14.,106.)));
	float scratch=smoothstep(.94,.99,hatch)*(1.-smoothstep(.002,.021,length(fwidth(p))));
	ALBEDO=base*mix(1.,.51,scratch);
	EMISSION=vec3(.008,.003,.012)+base*(vec3(.257,.148,.349)+.195*bounce);
	EMISSION+=rim*bounce*(.158+gilt*.104)+vec3(.0,.032,.031)*afterglow;
	EMISSION+=glow*c*mix(vec3(2.),vec3(2.84,1.23,.316),step(.88,c.r));
}

void light(){
	float nl=dot(NORMAL,LIGHT);
	float ramp=.174*smoothstep(-.35,-.28,nl)+.446*smoothstep(-.04,.067,nl)+.228*smoothstep(.68,.77,nl);
	float spec=dot(reflect(-LIGHT,NORMAL),VIEW);
	DIFFUSE_LIGHT+=ramp*LIGHT_COLOR*ATTENUATION*.318;
	SPECULAR_LIGHT+=LIGHT_COLOR*(.023*smoothstep(.655,.708,spec)+.124*smoothstep(.92,.966,spec))*ATTENUATION;
}
