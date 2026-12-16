shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://dev/servo3d/night/noise.gdshaderinc"
varying vec2 world;
uniform float time_s;
uniform vec2 player;
uniform vec2 boss;
uniform vec3 lamp;
uniform vec3 jet_l;
uniform vec3 jet_r;
uniform float drive;
uniform vec3 boot_l;
uniform vec3 boot_r;
uniform vec3 pad_l;
uniform vec3 pad_r;
uniform float landed;
uniform float lift;
uniform vec4 track;
uniform float reach = -4.;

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

vec3 concrete(vec2 p,float grainy,float r,float theta,float detail) {
	vec2 tile = abs(mod(p+.63,3.)-1.5);
	float seam = min(tile.x,tile.y);
	float bolt = length(tile-.117);
	float dust = mix(.5,grain(p*vec2(4.,38.)),detail);
	float wear = smoothstep(.18,.46,grainy);
	float stripe_mask = stripe(r-11.79,.075);
	float lane = stripe(abs(p.x)-4.5,.052)*step(5.,abs(p.y))*step(r,10.8);
	float dashes = smoothstep(.47,.55,cos(theta*48.));
	float paint = max(lane,stripe(r-10.95,.055)*dashes);
	vec3 base = vec3(.021,.028,.04)*(.47+grainy)*(.83+.27*dust);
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
	float core = exp(-83.*delta-.84*abs(h-9.));
	float bloom = exp(-30.*delta-.22*abs(h-9.));
	float beacon = exp(-30.*rail-.85*abs(h-1.1));
	return (vec3(4.24,1.24,.20)*core + vec3(1.74,.56,.11)*bloom + vec3(2.31,.87,.17)*beacon)
		* (1.-smoothstep(15.,22.,length(p)));
}


// Contact follows the actual foot pivots. A foot in the air casts a softer shadow.
float sole(vec2 p, vec3 center, float size) {
	float h = max(0., center.y);
	vec2 v = (p-center.xz)/(size + h*.4);
	return (1.-smoothstep(.24,1.,dot(v,v))) * (1.-smoothstep(.02,size,h));
}

float shadow(vec2 p, float distance_r, float distance_s) {
	float feet = max(sole(p,boot_l,.36), sole(p,boot_r,.36));
	float claws = max(sole(p,pad_l,.92), sole(p,pad_r,.92));
	float shade = .39*(1.-smoothstep(.09,1.24,distance_r))/(1.+lift);
	shade += .31*(1.-smoothstep(1.2,3.8,distance_s));
	return clamp(landed*(shade + .71*feet + .73*claws),0.,.97);
}

float mark(vec2 p) {
	vec2 span = track.zw-track.xy;
	float t = clamp(dot(p-track.xy,span)/max(.001,dot(span,span)),0.,1.);
	float dist = length(p-track.xy-span*t)-reach;
	return 1.-smoothstep(.11,1.01,abs(dist));
}

// Distorted reflection of the working lamps. Their highlights stretch along
// a reflection ray when the view is grazing and remain compact from above.
float streak(vec3 ray, vec2 p, vec3 source) {
	vec3 v = source - vec3(p.x,0.,p.y);
	float d = max(dot(v,ray),0.);
	vec3 miss = v-ray*d;
	float weight = 1. + dot(miss,miss)*5.7;
	return 1./(weight*weight);
}

void fragment() {
	vec2 p = world;
	float r = length(p);
	float angle = atan(p.y,p.x);
	float footprint = max(length(dFdx(p)),length(dFdy(p)));
	float detail = 1.-smoothstep(.022,.11,footprint);
	float rough = grain(p*1.1)*.52+grain(p*6.)*.29+mix(.5,grain(p*27.),detail)*.19;
	float fine = mix(.5,grain(p*54.),detail);
	float grit = mix(rough, fine, .32);
	float puddle = 1.-smoothstep(.38,.60,rough);
	vec2 drops = ripple(p*2.9,time_s*2.75) + ripple(p*4.4+.83,time_s*3.1);
	vec2 gravel = mix(vec2(.5),vec2(grain(p*37.),fine),detail)-.5;
	vec2 line_noise = vec2(grain(p*vec2(24.,6.)),grain(p*vec2(8.,21.)))-.5;
	vec2 current = vec2(grain(p*vec2(1.2,6.1)),grain(p*vec2(2.4,8.5)))-.5;
	vec2 ripple_n = drops*.052*detail + gravel * mix(.152,.065,puddle) + current*.03 + line_noise*.074;
	vec3 normal = normalize(vec3(ripple_n.x,1.,ripple_n.y));
	vec3 view = (INV_VIEW_MATRIX * vec4(-VIEW,0.)).xyz;
	vec3 reflection = reflect(view,normal);
	float fresnel = pow(1.-clamp(-dot(normal,view),0.,1.),3.);
	vec3 base = concrete(p,grit,r,angle,detail);
	float shade = shadow(p, length(p-player), length(p-boss));
	float mute = max(shade, mark(p)*.68);
	float grate = stripe(r-12.65,.21);
	float slot = step(.32,fract(angle*280./PI))*stripe(r-12.65,.168);
	ALBEDO = mix(base,vec3(.031)*(1.-slot),grate)*(1.-.86*mute);
	ROUGHNESS = mix(mix(.423,.087,puddle),.72,mute)+.11*grate;
	METALLIC = mix(.23,.44,puddle)*(1.-mute);
	SPECULAR = .54*(1.-mute);
	AO = 1.-mute;
	NORMAL = normalize((VIEW_MATRIX * vec4(normal,0.)).xyz);
	EMISSION = flood(p,reflection)*(.20+.80*puddle)*(.22+fresnel)*(1.-grate)*(1.-mute);
	if (drive >= 0. && landed > .5) {
		float glint = streak(reflection,p,lamp) + .47 * (streak(reflection,p,jet_l) + streak(reflection,p,jet_r));
		float spill = streak(reflection,p,vec3(player.x,.73+lift,player.y));
		vec3 amber = mix(vec3(1.,.32,.048),vec3(1.,.078,.023),drive);
		vec3 lights = glint*amber*1.24 + spill*vec3(.018,.32,.27);
		EMISSION += lights*(.25+.75*puddle)*(.47+fresnel)*(1.-mute);
	}
	EMISSION += vec3(.016,.03,.067)*length(drops)*detail*(1.-mute);
}
