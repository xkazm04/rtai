shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://dev/servo3d/night/noise.gdshaderinc"

uniform float flash = 0.0;
uniform float powered = 0.0;
uniform float live = 1.0;
uniform float express = 0.0;
instance uniform bool turbine = false;
varying vec3 local;
varying vec3 object_normal;

void vertex() {
	local = VERTEX;
	object_normal = NORMAL;
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 axis = abs(object_normal);
	float edge = smoothstep(.025,.25,1.-max(axis.x,max(axis.y,axis.z)));
	vec2 p = local.xy + local.z * vec2(.37,.73);
	float footprint = length(fwidth(p));
	float detail = 1. - smoothstep(.009,.036,footprint);
	float micro = 1. - smoothstep(.003,.014,footprint);
	float n = mix(grain(p*9.), grain(p*39.), .82*detail);
	float fleck = grain(p*89.);
	n = mix(n,fleck,.49*micro);
	float grit = mix(.5,grain(p*vec2(57.,6.5)),detail);
	float wear = smoothstep(.8,.975,n+.117*edge+.061*grit)*detail;
	float ivory = smoothstep(.87,.98,c.r)*smoothstep(.59,.71,c.g);
	c = mix(c,vec3(.85,.8,.75),ivory);
	float led = step(.93,COLOR.g);
	vec3 steel = vec3(.034,.042,.063);
	float metal = 1.-smoothstep(.096,.49,c.r);
	vec3 paint = mix(c * vec3(1.,.87,.76) * (.74 + .42*n),steel,wear);
	float scuff = grain(p*vec2(23.,5.6));
	float salt = smoothstep(.67,.91,scuff)*smoothstep(.36,.79,grain(p*34.7))*detail;
	ALBEDO = max(paint*(1.-salt*.39),steel*.17);
	// Resolve small rain beads into roughness before the camera loses the highlights.
	vec2 bead = vec2(grain(p*66.),grain(p*75.+3.7)) - .5;
	NORMAL = normalize(NORMAL + vec3(bead*.066*micro,0.));
	METALLIC = mix(.23,.75,max(wear,metal));
	ROUGHNESS = clamp(.212 + grit*.106 + n*.10 - .061*edge + .071*(1.-detail),.218,.55);
	SPECULAR = .44;
	CLEARCOAT = .31;
	CLEARCOAT_ROUGHNESS = .31;
	float grazing = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float top = (INV_VIEW_MATRIX * vec4(NORMAL,0.)).y;
	vec3 rim = mix(vec3(.064,.037,.019),vec3(.48,.78,1.23),smoothstep(-.2,.80,top));
	vec3 amber = mix(vec3(1.,.32,.031),vec3(1.,.082,.011),express);
	vec3 diode = mix(vec3(.05,.98,1.),amber,step(.8,c.r));
	EMISSION = diode * led*6.05*live + rim*grazing + ALBEDO*.081;
	vec3 r = reflect(-VIEW,NORMAL);
	float warm = pow(max(0.,dot(r,normalize(vec3(-.69,.36,-.63)))),11.);
	float cool = pow(max(0.,dot(r,normalize(vec3(.33,.51,-.85)))),23.);
	EMISSION += (vec3(1.,.48,.15)*warm+vec3(.48,.71,1.06)*cool)*(.27+edge*1.64)*n;
	float drops = smoothstep(.73,.97,fleck)*micro*smoothstep(-.4,.51,top);
	EMISSION += vec3(.19,.25,.32)*drops;
	if (turbine) {
		// Lower work lights are fixed to the shroud as the impeller spins inside.
		float radius = length(local.xz);
		float low = smoothstep(.09,.40,-(MODEL_MATRIX*vec4(local,0.)).y);
		float lens = 1.-smoothstep(.011,.026+fwidth(radius),abs(radius-1.026));
		float cap = smoothstep(.17,.22, local.y);
		EMISSION += amber * live * cap * (4.4*lens*low + .18*low);
	}
	// The paint remains visible through the hit flash.
	EMISSION += flash*(vec3(.088,.032,.009)+vec3(1.,.68,.37)*(edge*.48+c.r*.57));
	EMISSION += powered*vec3(.023,1.,.88)*(.135+grazing*1.26);
}
