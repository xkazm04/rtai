shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// The four swatches retain a gutter when reflecting the texture at its seam.
instance uniform float power = 1.;
instance uniform float nap = 0.;
instance uniform float furnace = 0.;
instance uniform vec2 eyes = vec2(0.,1.);
uniform float distant = 0.;
uniform bool crew = false;
uniform sampler2D painted : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D finish : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D gallery : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 local_p;
varying vec3 local_n;
varying vec3 world_p;
varying flat vec4 surface_id;
varying flat float radiance;

float match_swatch(vec3 color, vec3 expected) {
	return 1.0-step(.008, length(color-expected));
}

void vertex(){
	if (crew && match_swatch(COLOR.rgb, vec3(1.,1.,.611)) > .5) {
		float offset = abs(VERTEX.x)-.087;
		float squint = (VERTEX.y-.059)*eyes.y;
		float angry = .317*offset*max(0.,eyes.x);
		float smile = (.013-4.1*offset*offset)*max(-eyes.x,0.);
		VERTEX.y = .059 + squint + angry + smile;
	}
	local_p = VERTEX;
	local_n = NORMAL;
	world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 c = COLOR.rgb;
	// Map authored vertex paint into lacquer, brocade, hide or bronze.
	float silk = match_swatch(c, vec3(.080,.014,.112)) + match_swatch(c, vec3(.041,.009,.063));
	float hide = match_swatch(c, vec3(.235,.014,.095)) + match_swatch(c, vec3(.141,.012,.038))
				+ match_swatch(c, vec3(.053,.008,.019));
	float bronze = match_swatch(c, vec3(.018,.147,.133)) + match_swatch(c, vec3(.004,.038,.053))
				+ match_swatch(c, vec3(.220,.051,.020));
	float gold = match_swatch(c, vec3(.565,.202,.036)) + match_swatch(c, vec3(1.,.515,.038))
				+ match_swatch(c, vec3(1.,.624,.091)) + match_swatch(c, vec3(.855,.283,.011));
	radiance = match_swatch(c,vec3(1.,1.,.611)) + match_swatch(c,vec3(1.,.905,.283)) + match_swatch(c,vec3(1.,.982,.314))
				+ match_swatch(c,vec3(.065,.965,.644)) + match_swatch(c,vec3(.631,.238,.973));
	surface_id = vec4(silk,hide,bronze,gold);
}

vec3 swatch(vec2 st, vec2 tile, float lod) {
	vec2 wrapped = 1.-abs(fract(st*.5)*2.-1.);
	return textureLod(finish, tile+wrapped*.473+.013, lod).rgb;
}

vec3 enamel(vec3 p, vec3 w) {
	// This is the worn enamel above the steel, in local space so a turning
	// limb never leaves its scratches hanging in the air behind it.
	p = vec3(.383,.456,.751) + p*.676;
	float mip = clamp(log2(max(.001,length(fwidth(p))*416.)),0.,6.1);
	vec2 yz = vec2(p.z, -p.y);
	vec2 xy = vec2(p.x, -p.y);
	vec3 sample_x = textureLod(painted,yz,mip).rgb;
	vec3 sample_y = textureLod(painted,p.xz,mip).rgb;
	vec3 sample_z = textureLod(painted,xy,mip).rgb;
	vec3 tint = sample_x*w.x + sample_y*w.y + sample_z*w.z;
	return clamp(tint*vec3(1.0,1.22,1.52),vec3(.001),vec3(1.0));
}

vec3 paint(vec3 p, vec3 n, vec2 tile){
	vec3 w = pow(abs(n),vec3(6.));
	w /= max(.001, w.x+w.y+w.z);
	if (crew && tile.x < .1 && tile.y < .1) return enamel(p,w);
	float mip = clamp(log2(max(.001,length(fwidth(p))*335.)),0.,4.7);
	return swatch(p.zy,tile,mip)*w.x + swatch(p.xz,tile,mip)*w.y + swatch(p.xy,tile,mip)*w.z;
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 n = normalize(mat3(INV_VIEW_MATRIX)*NORMAL+vec3(1e-6));
	vec3 dir = normalize(world_p-CAMERA_POSITION_WORLD);
	float edge = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float silk = surface_id.r;
	float hide = surface_id.g;
	float bronze = surface_id.b;
	float gold = surface_id.a;
	float fabric = silk+hide;
	float skin = match_swatch(c,vec3(.776,.387,.195))+match_swatch(c,vec3(.552,.184,.093));
	float alloy = bronze+gold;
	vec2 tile = vec2(alloy+hide, fabric)*.5;
	vec3 p = vec3(.183,.369,.113)+local_p*mix(1.47,.592,silk);
	vec3 patina = paint(p, local_n, tile);
	float lum = dot(patina,vec3(.299,.587,.114));
	float wear = 1.-smoothstep(.043,.194,lum);
	float iron = (1.-smoothstep(.032,.167,c.r))*(1.-smoothstep(.04,.211,c.g));
	vec3 base = c*mix(vec3(.71), vec3(1.05),patina);
	base = mix(base,vec3(.052,.031,.023),wear*.74*(1.-iron));
	base = mix(base,vec3(.013,.032,.031)+patina*vec3(.836,1.52,1.671),bronze);
	base = mix(base,c*vec3(.914,.815,.583)*(1.15+lum)+patina*.19,gold);
	base = mix(base,vec3(.033,.002,.071)+patina*vec3(1.84,1.61,.987),silk);
	base = mix(base,c*(.44+patina.r*3.014),hide);
	base = mix(base,c*vec3(.771,.72,.69),skin);
	if (crew) {
		float gouge = 1.-smoothstep(.143,.733,lum);
		float rust = smoothstep(.184,.4,patina.r-patina.g);
		vec3 painted_base = c*mix(vec3(.293),vec3(1.19),patina);
		painted_base = mix(painted_base,vec3(.046,.016,.018),gouge*(.951-.78*iron));
		painted_base += vec3(.315,.041,.002)*rust;
		base = mix(painted_base,base,alloy);
		wear = max(wear,gouge);
	}
	float glaze = clamp(.475+.08*iron+.18*wear+.22*hide+.39*silk-.151*gold-.099*bronze,.3,.77);
	glaze = mix(glaze,.793,skin);
	if (crew) glaze = clamp(glaze-.131+.221*wear,.161,.714);
	float metal = clamp(.093+.374*iron+bronze*.581+gold*.649-fabric,.0,.909);
	vec3 reflected = reflect(dir,n);
	vec2 uv = vec2(atan(reflected.z,reflected.x+1e-6)*.47746,.853-.391*abs(reflected.y));
	vec3 casino = textureLod(gallery,uv,1.27+glaze*6.66).rgb;
	vec3 rim = mix(vec3(.046,.472,.567),vec3(.374,.106,.428),smoothstep(-.44,.465,n.y));
	vec3 metal_color = mix(vec3(.591,.872,.85),vec3(1.,.678,.326),gold);
	float polish = (.14+.83*metal)*(1.-glaze)*(.101+.743*edge*edge);
	vec3 shine = casino*polish*metal_color*3.918;
	vec3 light = rim*(.016+.289*(edge*edge*edge))*(.4+metal+silk*.61);
	if (crew) {
		// Warm overhead lamp, cool reflected reservoir and plum back light.
		float rim_light = smoothstep(.45,.94,edge);
		vec3 hue = mix(vec3(.113,.806,.672),vec3(.718,.066,.421),smoothstep(-.5,.4,n.x));
		light += (.21+.49*metal)*rim_light*hue;
		light += vec3(.862,.419,.142) * smoothstep(.943,.984,dot(reflected,normalize(vec3(-.25,.567,.477))));
	}
	light += base*vec3(.028,.014,.042);
	light += vec3(.024,.158,.163)*max(-n.y,0.)*(.25+.75*metal);
	vec3 glow = mix(c*vec3(.56,2.,2.8),vec3(2.94,.974,.083),step(.88,c.r));
	glow = mix(glow, vec3(5.831,3.54,1.836),match_swatch(c,vec3(1.,1.,.611)));
	float wick = match_swatch(c,vec3(1.,.905,.283));
	float glass = .274+.331*(1.-edge*edge)+.056*sin(local_p.y*105.);
	glow *= mix(1.,glass,wick);
	glow = mix(glow,vec3(3.84,.182,.027),furnace);
	ALBEDO = mix(base,c*.13,radiance) * (1.-.49*distant);
	ALBEDO = mix(ALBEDO, c * (.803 + .143 * lum), nap);
	METALLIC = metal * (1.-nap);
	ROUGHNESS = mix(glaze, .976, nap);
	SPECULAR = mix(.281,.151,fabric);
	EMISSION = (shine+light)*(1.-.84*distant)*(1.-.76*skin)+radiance*glow*(1.-.337*distant)*power;
	EMISSION += skin * vec3(.031,.011,.006);
	EMISSION = mix(EMISSION, c * (.041+.214*edge*edge), nap);
}
