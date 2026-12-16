shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://dev/servo3d/night/noise.gdshaderinc"
varying vec2 world;
uniform float time_s;
uniform vec2 player;
uniform vec2 boss;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

float stripe(float d,float width) {
	return 1. - smoothstep(width,width+max(.002,fwidth(d)),abs(d));
}

vec2 ripple(vec2 p,float t) {
	vec2 cell = floor(p);
	vec2 q = fract(p) - .5 + .31*(vec2(hash(cell),hash(cell+31.5))-.5);
	float phase = fract(t+hash(cell+7.13));
	float dist = length(q);
	float d = dist-.35*phase;
	float ring = sin(d*73.)*exp(-abs(d)*17.)*(1.-phase);
	return ring*q/max(dist,.001);
}

vec3 concrete(vec2 p, float grainy, float r, float theta) {
	vec2 tile = abs(mod(p+.63,3.)-1.5);
	float seam = min(tile.x,tile.y);
	float bolt = length(tile-.117);
	float dust = grain(p*vec2(4.,38.));
	float wear = smoothstep(.18,.46,grainy);
	float stripe_mask = stripe(r-11.79,.075);
	float lane = stripe(abs(p.x)-4.5,.052)*step(5.,abs(p.y))*step(r,10.8);
	float dashes = step(.67,fract(theta*24./PI));
	float paint = max(lane,stripe(r-10.95,.055)*dashes);
	vec3 base = vec3(.025,.03,.044)*(.47+grainy)*(.83+.27*dust);
	base *= .82+.21*hash(floor((p+.63)/3.));
	base = mix(base,vec3(.31,.36,.38),paint*wear);
	float hazard = step(.54,fract(theta*56./PI+(r-11.38)*1.17));
	base = mix(base, vec3(.65,.23,.012),wear*max(stripe_mask,hazard*stripe(r-11.38,.22)));
	base *= 1.-.84*max(stripe(seam,.008),stripe(bolt,.033));
	return base;
}

// Projection of the lamps on the outer ring. Keep off-screen sources in puddles as the
// camera circles. Screen space reflections supply the actual duelists on the same surface.
vec3 flood(vec2 p, vec3 reflection) {
	vec2 ray = normalize(reflection.xz+vec2(.0001));
	float b = dot(p,ray);
	float dist = sqrt(max(0.,b*b+484.-dot(p,p)))-b;
	vec2 hit = p+ray*dist;
	float h = dist * max(0.,reflection.y) / max(length(reflection.xz),.01);
	float a = atan(hit.x,-hit.y);
	float delta = abs(fract(a*2./PI+.15)-.5);
	float rail = abs(fract(a*12./PI)-.5);
	float core = exp(-91.*delta-1.01*abs(h-9.));
	float bloom = exp(-30.*delta-.22*abs(h-9.));
	float beacon = exp(-30.*rail-.85*abs(h-1.1));
	return (vec3(4.,1.95,.49)*core + vec3(1.7,.61,.12)*bloom + vec3(1.65,.67,.22)*beacon)
		* (1.-smoothstep(15.,22.,length(p)));
}

void fragment() {
	vec2 p = world;
	float r = length(p);
	float angle = atan(p.y,p.x);
	float rough = grain(p*1.1)*.52+grain(p*6.)*.29+grain(p*27.)*.19;
	float fine = grain(p*54.);
	float grit = mix(rough, fine, .32);
	float puddle = 1.-smoothstep(.39,.59,rough);
	float close_up = 1.-smoothstep(.02,.09,fwidth(p.y));
	vec2 drops = ripple(p*2.9,time_s*2.75) + ripple(p*4.4+.83,time_s*3.1);
	vec2 gravel = vec2(grain(p*37.),fine)-.5;
	vec2 ripple_n = drops*.034*close_up + gravel * mix(.198,.068,puddle);
	vec3 normal = normalize(vec3(ripple_n.x,1.,ripple_n.y));
	vec3 view = (INV_VIEW_MATRIX * vec4(-VIEW,0.)).xyz;
	vec3 reflection = reflect(view,normal);
	float fresnel = pow(1.-clamp(-dot(normal,view),0.,1.),3.);
	vec3 base = concrete(p,grit,r,angle);
	float contact = mix(.36,1.,smoothstep(.26,1.05,length(p-player)));
	contact *= mix(.74,1.,smoothstep(1.7,3.8,length(p-boss)));
	base *= contact;
	float grate = stripe(r-12.65,.21);
	float slot = step(.32,fract(angle*280./PI))*stripe(r-12.65,.168);
	ALBEDO = mix(base,vec3(.031)*(1.-slot),grate);
	ROUGHNESS = mix(.422,.091,puddle) + .11*grate;
	METALLIC = mix(.26,.49,puddle);
	SPECULAR = .71;
	NORMAL = normalize((VIEW_MATRIX * vec4(normal,0.)).xyz);
	EMISSION = flood(p,reflection)*(.24+.76*puddle)*(.215+fresnel)*(1.-grate)*contact;
	EMISSION += vec3(.021,.036,.079)*length(drops)*close_up;
}
