shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://dev/servo3d/night/noise.gdshaderinc"

uniform float flash = 0.0;
uniform float powered = 0.0;
varying vec3 local;
varying vec3 object_normal;

void vertex() {
	local = VERTEX;
	object_normal = NORMAL;
}

void fragment() {
	vec3 c = COLOR.rgb;
	// Chip the paint on the bevels, leaving exposed steel.
	vec3 axis=abs(object_normal);
	float edge=smoothstep(.03,.23,1.-max(axis.x,max(axis.y,axis.z)));
	vec2 p = local.xy + local.z * vec2(.37,.73);
	float close_up = 1. - smoothstep(.015,.05,fwidth(p.y));
	float n = mix(grain(p*37.),hash(floor(p*98.)),.5*close_up);
	float grit=grain(p*vec2(65., 7.));
	float wear = smoothstep(.77,.925,n+.142*edge) * close_up;
	float led = step(.93,c.g);
	vec3 steel = vec3(.047,.054,.072);
	vec3 paint = mix(c * vec3(1.,.85,.79) * (.79 + .3*n),steel,wear);
	ALBEDO = max(paint,steel*.17);
	// A subtle break in the clearcoat from runoff and rain beads.
	vec2 bead = vec2(grain(p*72.), grain(p*65.+3.7))-.5;
	NORMAL = normalize(NORMAL + vec3(bead*.071,0.)*close_up);
	METALLIC = mix(.24,.79,max(wear,1.-smoothstep(.13,.5,c.r)));
	ROUGHNESS = clamp(.13 + grit*.19 + .18*n - .094*edge,.14,.67);
	CLEARCOAT = .43;
	CLEARCOAT_ROUGHNESS = .18;
	// A cool rim and warm working light stay visible in shadow.
	float grazing = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),4.);
	float top = (INV_VIEW_MATRIX * vec4(NORMAL,0.)).y;
	vec3 rim = mix(vec3(.016,.01,.004),vec3(.32,.61,1.14),smoothstep(-.17,.77,top));
	vec3 diode = mix(vec3(.09,.98,1.),vec3(1.,.36,.018),step(.8,c.r));
	EMISSION = diode * led*5.2 + rim*grazing + ALBEDO*.092;
	vec3 r = reflect(-VIEW,NORMAL);
	float warm = pow(max(0.,dot(r,normalize(vec3(-.69,.36,-.63)))),11.);
	float cool = pow(max(0.,dot(r,normalize(vec3(.33,.51,-.85)))),23.);
	EMISSION += (vec3(1.,.51,.19)*warm+vec3(.55,.77,1.08)*cool)*(.23+edge*1.87)*n;
	EMISSION += flash*vec3(1.,.75,.41)+powered*vec3(.03,1.,.91)*(.18+grazing*1.6);
}
