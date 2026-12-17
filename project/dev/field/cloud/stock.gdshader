shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;

// The sky, the cream flight deck and a narrow strip of sunset form a
// painted reflection map. Read normals in world space to retain the light
// direction through camera pushes and articulated parts.
uniform float flash = 0.;
uniform float powered = 0.;
uniform float discharge = 0.;
uniform float aid = 0.;
varying vec3 local;
varying vec3 world;

void vertex() {
	local = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float fleck(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

vec3 bounce(vec3 ray, float edge) {
	float day = smoothstep(-.38,.13,ray.y);
	float tide = smoothstep(-.27,-.184,ray.y) * (1.-smoothstep(-.167,-.04,ray.y));
	float white = smoothstep(.615,.793,ray.y);
	vec3 sky = mix(vec3(.216,.173,.227), vec3(.076,.153,.391),day);
	sky += tide*vec3(.183,.272,.477) + white*vec3(.471,.61,.697);
	return sky * (.043+.197*edge*edge);
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 normal = (INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz;
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW,NORMAL),0.)).xyz;
	float up = smoothstep(-.45,.64,normal.y);
	float edge = 1.-max(dot(VIEW,NORMAL),0.);
	float stroke = smoothstep(.846,.949,edge);
	float band = smoothstep(.502,.682,edge)*(1.-stroke);
	float glint = smoothstep(.721,.846,dot(ray,normalize(vec3(.693,.631,-.22))));
	float lamp = step(.93,c.g);
	float warm = smoothstep(.26,.64,c.r-c.b);
	float steel = 1.-smoothstep(.056,.29,abs(c.r-c.b));
	vec2 p = local.xy + local.z*vec2(.31,.731);
	float brush = fleck(floor(p*12.))+fleck(floor(p*31.))*.61;
	float detail = 1.-smoothstep(.005,.028,length(fwidth(p)));
	float worn = smoothstep(1.38,1.51,brush)*detail;
	vec3 base = c * (.963+.063*brush);
	base = mix(base,vec3(.093,.066,.096),.316*worn);
	base *= 1.-.674*stroke;
	float lift = smoothstep(.081,1.42,world.y);
	vec3 sky = mix(vec3(.267,.266,.394),vec3(.465,.592,.867),up);
	vec3 paper = vec3(.129,.077,.034)*(1.-up);
	vec3 fill = (sky+paper) * (.79+.21*lift) + warm*vec3(.207,.053,.019);
	vec3 bright = vec3(1.,.823,.542);
	float key = smoothstep(.191,.912,dot(normal,vec3(.651,.694,-.269)));
	ALBEDO = base;
	EMISSION = base*fill + vec3(.004,.006,.014);
	EMISSION += bounce(ray,edge)*(.317+.891*steel)*(1.-stroke);
	EMISSION += band*mix(vec3(.056,.133,.237),bright*.47,key);
	EMISSION += glint*bright*(.083+.093*up)*(1.-stroke);
	EMISSION += lamp*c*4.77 + flash*vec3(.81,.321,.054);
	EMISSION += powered*vec3(.032,.64,.76)*(.032+band+.27*edge);
	EMISSION += discharge*vec3(.41,.174,.017)*(.09+key*band);
	EMISSION += aid*vec3(.04,.496,.34)*(.22+edge);
}

void light() {
	float nl = dot(NORMAL,LIGHT);
	float fill = smoothstep(-.49,-.27,nl);
	float key = smoothstep(.011,.147,nl);
	float edge = smoothstep(.434,.581,nl);
	float shine = dot(reflect(-LIGHT,NORMAL),VIEW);
	float glint = smoothstep(.911,.963,shine);
	DIFFUSE_LIGHT += (fill*.197+key*.484+edge*.21)*vec3(1.,.899,.693)*ATTENUATION;
	SPECULAR_LIGHT += vec3(.176,.159,.124)*glint*ATTENUATION;
}
