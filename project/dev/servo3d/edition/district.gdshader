shader_type spatial;
render_mode unshaded, cull_disabled;
uniform bool masonry = false;
uniform bool train = false;

varying vec3 world;
varying vec3 local;
varying vec3 n;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	local = VERTEX;
	n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	float slot = COLOR.r;
	float bright = dot(n, normalize(vec3(-.72,.87,.318)));
	float shade = smoothstep(-.31,-.23,bright);
	float radius = length(world.xz);
	vec3 paint = mix(vec3(.02732, .05781, .11193), vec3(.05951, .14126, .20156), shade);
	vec2 pattern = fract(mat2(vec2(.8,.6),vec2(-.6,.8))*FRAGCOORD.xy/5.)-.5;
	float dots = 1.-smoothstep(.2,.34,length(pattern));
	if (masonry) {
		vec2 pier = (local.xy - vec2(0.,1.33))/vec2(5.85,3.54);
		float edge = length(pier);
		float brick = abs(fract(atan(pier.x, pier.y)*9.7)-.5);
		paint = mix(vec3(.03689, .08866, .15896), vec3(.09084, .1912, .2462), smoothstep(1.01,1.16,edge));
		paint = mix(paint, vec3(.35153, .45641, .36625), (1.-smoothstep(1.,1.09,edge))*smoothstep(.02,.06,brick));
		float strip = abs(fract((local.x + local.y)*2.) - .5);
		paint = mix(paint, vec3(.0185, .04519, .12477), (1.-smoothstep(.01,.21,strip))*.37);
		if (slot<.057) { paint = vec3(.04667, .07036, .15293); }
		float cap = smoothstep(5.03,5.08,local.y);
		paint = mix(paint, vec3(.02122, .03434, .09084), cap*.46);
	} else if (train) {
		paint = mix(vec3(.0382, .06848, .13563), vec3(.60383, .08228, .09759), shade);
		if(slot<.036) paint = vec3(.01938, .03689, .08866);
		else if(slot>.26) paint = mix(vec3(1., .73046, .3467), vec3(.90466, .19807, .09306), 1.-smoothstep(-.4,.15,local.y));
		else if(slot>.13) paint = vec3(1., .53328, .18116);
	} else if (radius < 29.) {
		paint = mix(vec3(.01938, .0356, .08438), vec3(.05448, .09306, .18116), shade);
		if(slot>.58) paint = vec3(1., .7913, .40198);
		else if(slot>.32) {
			float warn = step(.41,fract(local.x * 3. - local.y * 1.25));
			paint = mix(vec3(.02519, .03434, .09531), vec3(1., .45641, .13014), warn);
		} else if (slot>.22) paint = vec3(.62396, .17465, .11697);
		else if(slot>.105) paint = mix(vec3(.07227, .10224, .18782),vec3(.12477, .30499, .3467),shade);
		if (slot<.21) paint *= mix(.64,1.,smoothstep(0.,2.53,world.y)) * (1.-.19*dots);
	} else {
		if (slot>.35) paint = vec3(1., .76815, .28315);
		else if(slot>.20) paint = vec3(.77582, .30054, .18116);
		else if(slot>.11) paint = vec3(.07036, .12477, .20864);
	}
	float shadow = 1.-smoothstep(0.,6.,world.y);
	float gap = smoothstep(26.,35.,radius);
	paint = mix(paint, vec3(.69387, .30947, .27889), gap*(.04+.29*shadow));
	ALBEDO = paint;
}
