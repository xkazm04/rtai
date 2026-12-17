shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float pulse = 0.;
uniform float clock = 0.;
uniform float hostile = 0.;
uniform float engine = 0.;
uniform float soot = 0.;
varying vec3 local;
float grit(vec2 p){
	vec3 z=fract(p.xyx*vec3(.1031,.11369,.13787));
	z+=dot(z,z.yzx+19.19);
	return fract((z.x+z.y)*z.z);
}
void vertex() { local=VERTEX; }
void fragment(){
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 v=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
	if(dot(n,v)<0.)n=-n;
	vec3 r=reflect(-v,n);
	float incidence=max(dot(n,v),0.);
	float edge=pow(1.-incidence,3.);
	vec3 b=COLOR.rgb;
	float glass=step(b.r,.013)*step(.043,b.b);
	float lamp=step(.987,b.b)*step(.88,b.r);
	float orange=step(.16,b.r-b.b);
	float sky=smoothstep(-.4,.74,n.y);
	float key=pow(max(0.,dot(n,normalize(vec3(.712,.61,-.381)))),2.);
	float shadow=smoothstep(.78,1.35,abs(local.x))+smoothstep(.213,.643,local.y);
	vec3 c=b*mix(vec3(.058,.049,.093),vec3(.657,.528,.582),sky)*(.64+.36*min(shadow,1.));
	c+=b*key*vec3(.219,.262,.619);
	c+=b*orange*vec3(.63,.691,.026);
	c+=b*hostile*vec3(.67,.411,.399);
	vec2 uv=(local.xy+local.z*vec2(.31,.82));
	float detail=1.-smoothstep(.011,.051,length(fwidth(uv)));
	float g=grit(floor(uv*141.));
	float wear=step(.969,g)*step(.79,grit(floor(uv*32.)));
	vec2 seam=abs(fract(uv*vec2(1.66,1.03))-.5);
	c*=1.+detail*((g-.5)*.136-.67*wear-.293*step(.495,max(seam.x,seam.y)));
	float ripple=sin(clock*4.2 +local.z*3.+local.x*2.);
	float stripe=pow(abs(cos(r.x*12.+r.z*17.+ripple*.122)),28.);
	float rim=pow(max(dot(r,normalize(vec3(-.442,.667,-.711))),0.),14.);
	float sun=pow(max(dot(r,normalize(vec3(.882,.278,-.38))),0.),41.);
	float neon=pow(abs(sin(r.z*8.46+r.y*9.)),6.);
	vec3 city=vec3(.119,.153,.351)*stripe+vec3(.079,.022,.163)*neon;
	c+=city*(edge*.84+glass*2.46+.33)*(1.-.674*orange);
	c+=vec3(.177,.253,.528)*(rim*1.68+edge*.524)*(1.-.834*orange);
	c+=vec3(1.,.51,.255)*sun*(1.31+edge);
	c+=vec3(1.12,.19,.146)*smoothstep(.911,1.,local.z*.54)*(.054+engine*.131);
	float scorch=1.-smoothstep(.014,.117,abs(abs(local.x)-1.22));
	c*=1.-scorch*.13*smoothstep(.15,1.9,local.z);
	float strike=exp(-length(local.xz-vec2(-2.436,.811))*1.437);
	strike+=.773*exp(-length(local.xz-vec2(1.191,.571))*1.384);
	float score=clamp(strike*soot*2.843+soot*(g-.46)*.376,0.,.884);
	c*=1.-score;
	c+=vec3(1.,.092,.014)*score*wear*(.663+.48*ripple);
	float topcoat=1.-.311*exp(-abs(abs(local.x)-1.812)*3.241);
	c*=mix(.694*topcoat,.819,hostile);
	// Countersunk fasteners follow the sweep of each wing. Fade the
	// impressions as soon as the pitch drops below a few screen pixels.
	vec2 panel=vec2(abs(local.x),local.z-abs(local.x)*.328)*vec2(.972,1.56);
	vec2 band=abs(fract(panel)-.5);
	vec2 fw=max(fwidth(panel),vec2(.001));
	vec2 groove=(1.-smoothstep(vec2(.003),fw*.82+vec2(.003),band));
	vec2 studs=vec2(fract(panel.x*7.)-.5,(band.y-.066)*7.);
	float rivet=1.-smoothstep(.059,.102+fw.x*4.,length(studs));
	float plated=detail*smoothstep(.86,1.92,abs(local.x));
	c*=1.-plated*max(.564*max(groove.x,groove.y),.721*rivet);
	// A red instrument reflection travels across the interceptor canopy.
	float closeup=1.-smoothstep(19.,48.,length(VERTEX));
	float coating=hostile*closeup;
	c*=1.-coating*(1.-orange)*.592;
	c+=vec3(.692,.012,.003)*glass*coating*(stripe+.184*neon);
	c+=vec3(2.33,.463,2.77)*lamp;
	c+=vec3(3.43,1.67,.42)*pulse;
	float mist=smoothstep(21.,252.,length(VERTEX));
	ALBEDO=mix(c,vec3(.063,.094,.186),mist*.69);
}
