shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec2 worker;
uniform float lift;
uniform vec2 rear;
uniform vec2 front;
varying vec2 world;
varying vec3 shade;
varying vec3 day;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float grain(vec2 p) {
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	vec2 i=floor(p);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float strike(float d,float w) {
	float dw=max(.001,fwidth(d));
	return (1.-smoothstep(w-.48*dw,w+.48*dw,abs(d)))*min(1.,2.*w/dw);
}
float contact(vec2 p,vec2 origin,float r) {
	vec2 offset=(p-origin)/r;
	return 1.-smoothstep(.31,1.21,dot(offset,offset));
}

// The same parcel stamp appears in the dock boards and on the freight doors.
float crest(vec2 p) {
	p.x = abs(p.x);
	float box = max(abs(p.y) + .55 * p.x - 1.29, p.x - 1.19);
	float packed = max(strike(box,.08), strike(p.y + .018 - .55*p.x,.072)*step(p.x,1.19));
	float join = strike(p.x,.075)*step(0.,p.y)*step(p.y,1.29);
	float y = p.y+.12*(p.x-1.42);
	float side = step(1.43,p.x)*step(p.x,3.55-y*.76);
	float fins = strike(y,.133) + strike(abs(y)-.45,.126);
	return max(max(packed,join),side*fins);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}

void fragment() {
	vec2 p = world;
	float radial = length(p);
	float angle = atan(p.y,p.x);
	vec2 cell = vec2(1.05,3.8);
	vec2 slot = p / cell;
	slot.y += floor(slot.x)*.381;
	vec2 edge = abs(fract(slot)-.5)*cell;
	float plate = hash(floor(slot));
	float scratch = grain(p*vec2(34.,1.4));
	float wear = grain(p*vec2(11.,5.9));
	float shallow = smoothstep(.007,.041,fwidth(p.x));
	vec3 plank = mix(vec3(.9131, .58408, .29614), vec3(1., .83077, .54572), .39*plate+.36*wear+.25*scratch);
	float cut = (1.-shallow)*smoothstep(.75,.82,scratch);
	plank = mix(plank, vec3(.30947, .09306, .14126), cut*.37);
	float seam = max(strike(.525-edge.x,.006),strike(1.9-edge.y,.008));
	float pin = length(edge-vec2(.445,1.803));
	float stud = strike(pin-.026,.009);
	float rim = strike(pin-.051,.011);
	plank = mix(plank, vec3(1., .9131, .7011), rim);
	plank = mix(plank, vec3(.13287, .04231, .08866), max(seam,.85*stud));
	float logo = crest(p) * (.44 + .49*wear);
	plank = mix(plank, vec3(.45641, .12477, .09531), logo*.42);
	float outer = smoothstep(11.7,12.,radial);
	plank = mix(plank, vec3(.0648, .17144, .25415), .74*outer);
	float lip = max(strike(radial-12.31,.069),strike(radial-16.97,.086));
	float stripe = smoothstep(.057,.12,fract(angle*59./PI+.62*radial));
	float bars = strike(radial-12.68,.22)*stripe;
	float rail = max(strike(radial-14.41,.054),strike(radial-14.63,.023));
	plank = mix(plank, vec3(.03955, .03434, .0865), .71*max(lip,rail));
	plank = mix(plank, vec3(1., .80695, .50888), .8*bars);
	float run = max(strike(radial-11.68,.084),strike(radial-11.23,.019));
	float band = strike(radial-11.91,.121)*step(.15,fract(angle*42./PI));
	float track = max(strike(radial-5.06,.027),strike(radial-5.16,.024));
	plank = mix(plank, vec3(.11954, .03689, .07036), .58*track);
	plank = mix(plank, vec3(.03071, .03071, .07227), max(run,band));
	float rivet = contact(p,worker,.52+lift*.11)/(1.+lift*2.7);
	float contact_shade = max(rivet,max(contact(p,rear,.67),contact(p,front,.67)));
	vec2 dots = fract(mat2(vec2(.8,.6),vec2(-.6,.8))*FRAGCOORD.xy/5.)-.5;
	float dot_ink = 1.-smoothstep(.19,.34,length(dots));
	shade = mix(vec3(.09306, .0865, .1912), vec3(.02519, .0185, .07227), dot_ink*.64);
	shade = mix(shade, vec3(.0075, .00802, .02624), contact_shade);
	day = mix(plank, shade, contact_shade);
	ALBEDO = vec3(1.);
}
void light() {
	DIFFUSE_LIGHT += mix(shade, day, ATTENUATION);
}
