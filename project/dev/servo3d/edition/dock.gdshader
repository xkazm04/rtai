shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec2 worker;
uniform float charge;
uniform vec2 bearing;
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
	vec3 plank = mix(vec3(.66539, .35153, .15896), vec3(1., .83077, .60383), .31*plate+.28*wear+.41*scratch);
	float k = p.x*108. + 2.71*wear + cos(p.y*.82);
	float mark = mix(smoothstep(.03,.52,sin(k)),.41,smoothstep(.98,3.8,fwidth(k)));
	float cut = (1.-.44*shallow)*smoothstep(.36,.79,scratch) * (.36+.64*mark);
	plank = mix(plank, vec3(.01521, .01033, .00802), cut*.96);
	float seam = max(strike(.525-edge.x,.011),strike(1.9-edge.y,.014));
	float pin = length(edge-vec2(.445,1.803));
	float stud = strike(pin-.026,.009);
	float rim = strike(pin-.051,.011);
	plank = mix(plank, vec3(1., .9131, .7011), rim);
	plank = mix(plank, vec3(.03689, .01764, .00972), max(seam,.85*stud));
	float logo = crest(p) * (.44 + .49*wear);
	plank = mix(plank, vec3(.13843, .05951, .02029), logo*.42);
	float outer = smoothstep(11.7,12.,radial);
	plank = mix(plank, vec3(.41254, .23074, .10462), .58*outer);
	float lip = max(strike(radial-12.31,.069),strike(radial-16.97,.086));
	float stripe = smoothstep(.057,.12,fract(angle*59./PI+.62*radial));
	float bars = strike(radial-12.68,.22)*stripe;
	float rail = max(strike(radial-14.41,.054),strike(radial-14.63,.023));
	plank = mix(plank, vec3(.01764, .0137, .01033), .71*max(lip,rail));
	plank = mix(plank, vec3(1., .80695, .50888), .8*bars);
	float run = max(strike(radial-11.68,.084),strike(radial-11.23,.019));
	float band = strike(radial-11.91,.121)*step(.15,fract(angle*42./PI));
	float track = max(strike(radial-5.03,.024),strike(radial-5.26,.028));
	plank = mix(plank,vec3(1., .84687, .61721),strike(radial-5.145,.107)*.88);
	plank = mix(plank, vec3(.04667, .02416, .0137), .91*track);
	plank = mix(plank, vec3(.02217, .01229, .00802), max(run,band));
	float rivet = contact(p,worker,.52+lift*.11)/(1.+lift*2.7);
	float contact_shade = max(rivet,max(contact(p,rear,.67),contact(p,front,.67)));
	shade = mix(vec3(.01521, .01033, .00802), vec3(.0999, .04817, .02416), mark*wear);
	shade = mix(shade, vec3(.00913, .007, .00561), contact_shade);
	day = mix(plank, shade, contact_shade);
	vec2 stance = p-worker;
	vec2 side = vec2(-bearing.y,bearing.x);
	float lateral = dot(stance,side);
	float depth = dot(stance,bearing);
	float bolt = 1.-smoothstep(.17,.95,length(vec2(lateral-.72,depth)));
	float trail = strike(depth-1.92+.266*lateral,.162)*smoothstep(.31,.67,lateral);
	float amber = charge*trail*(.61+.37*wear);
	vec3 teal = vec3(.11954, .98225, .65141);
	vec3 orange = vec3(1., .17465, .00561);
	day = mix(mix(day,teal,charge*bolt*.61),orange,amber);
	shade = mix(mix(shade,teal,charge*bolt*.28),orange,amber);
	ALBEDO = vec3(1.);
}
void light() {
	DIFFUSE_LIGHT += mix(shade, day, ATTENUATION);
}
