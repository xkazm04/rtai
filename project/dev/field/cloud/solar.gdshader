shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float charge;
uniform float flash;
uniform float heat;
uniform float calm;
uniform float phase;
instance uniform vec4 relay = vec4(0.);
varying vec3 local;
varying vec3 world;

void vertex() {
	local = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

void fragment() {
	vec3 c = COLOR.rgb;
	float ceramic = smoothstep(.042,.176,c.b - c.r);
	float brass = smoothstep(.038,.41,c.r - c.b);
	float lamp = step(.93,c.g);
	vec3 sky_n = (INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz;
	float up = smoothstep(-.62,.65,sky_n.y);
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW,NORMAL),0.)).xyz;
	float canopy = smoothstep(.39,.718,ray.y);
	float grazing = smoothstep(.701,.846,dot(ray,normalize(vec3(.631,.681,-.315))));
	float edge = 1.-max(dot(NORMAL,VIEW),0.);
	float stroke = smoothstep(.879,.948,edge);
	float rim = smoothstep(.416,.809,edge)*(1.-stroke);
	float shine = smoothstep(.933,.999,sin(phase*.553 + dot(world,vec3(.73,.65,-.538))));
	float key = .097 + .178*up + .187*charge;
	float strips = smoothstep(.56,.98,sin(local.z*4.68 - phase*3.1));
	vec3 sea = mix(vec3(.24,.278,.462),vec3(.463,.542,.716),up);
	vec3 gold = mix(vec3(1.,.51,.086),vec3(1.,.101,.012),heat);
	gold = mix(gold,vec3(.036,.995,.893),calm);
	vec3 blue = mix(c,vec3(c.b*.41,c.g*.91,c.b*.96),heat*ceramic);
	vec3 base = mix(blue,c*vec3(1.,.512,.47),heat*brass);
	base = mix(base,vec3(.025,.013,.046),stroke);
	float level = relay.w * (1.-.52*calm);
	float band = step(.0,local.z + 1.63*(level-.68));
	base = mix(base,vec3(.014,.091,.26)+relay.rgb*.39,level*(.35+.65*band)*ceramic);
	gold = mix(gold,relay.rgb,smoothstep(.03,1.,level));
	float panel = smoothstep(.06,.274,abs(local.x));
	float sweep = fract(ray.x*.503+ray.y*.416 + world.x*.126 - world.z*.039 + .5);
	float streak = smoothstep(.508,.554,sweep)*(1.-smoothstep(.559,.651,sweep));
	base *= 1.+ceramic*(.154*canopy-.148*panel);
	ALBEDO = base;
	EMISSION = sea*base+vec3(.005,.007,.018);
	EMISSION += rim*vec3(.096,.153,.283)*(.29+.71*up);
	EMISSION += ceramic*(.049*canopy+.127*streak)*vec3(.42,.694,1.)*(1.-stroke);
	EMISSION += (brass*vec3(.96,.61,.184)+vec3(.18,.161,.138))*grazing*.576;
	EMISSION += brass*(1.-stroke)*(1.-up)*vec3(.116,.046,.017);
	EMISSION += brass*rim*vec3(.26,.207,.086);
	EMISSION += gold*brass*(key*.54+shine*.193+charge*.76+heat*.184);
	EMISSION += ceramic*vec3(.21,.341,.681)*shine*key;
	EMISSION += ceramic*(heat*.16+charge*.33)*gold*strips;
	EMISSION += relay.rgb * level * (.094*ceramic+brass*.39+strips*ceramic*.27);
	EMISSION += lamp*gold*(4.67 + 2.8*charge) + flash*vec3(.534,.314,.184);
}

void light() {
	float nl = dot(NORMAL,LIGHT);
	float fill = smoothstep(-.39,-.27,nl);
	float key = smoothstep(.019,.084,nl);
	float edge = smoothstep(.481,.554,nl);
	float shine = dot(reflect(-LIGHT,NORMAL),VIEW);
	float glint = smoothstep(.856,.945,shine);
	DIFFUSE_LIGHT += (fill*.21+key*.484+edge*.21)*vec3(1.,.946,.763)*ATTENUATION;
	SPECULAR_LIGHT += vec3(.16,.149,.143)*glint*ATTENUATION;
}
