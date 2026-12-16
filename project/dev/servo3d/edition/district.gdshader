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
	if (length(world.xz)>29. && length(world.xz)<39.) {
		float offset = 1.-dot(normalize(world.xz),normalize(vec2(-.365,-1.)));
		VERTEX.y += (2.84*smoothstep(.0,.132,offset)-.67)/max(.001,length(MODEL_MATRIX[1].xyz));
		world.y = (MODEL_MATRIX * vec4(VERTEX,1.)).y;
	}
	n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	float slot = COLOR.r;
	float bright = dot(n, normalize(vec3(-.72,.87,.318)));
	float shade = smoothstep(-.31,-.23,bright);
	float radius = length(world.xz);
	vec3 paint = mix(vec3(.0137, .01033, .00802), vec3(.05127, .0319, .02029), shade);
	float k = dot(world, vec3(32., 9., 21.));
	float dots = mix(smoothstep(.31,.67,sin(k)), .35, smoothstep(1.,3.4,fwidth(k)));
	if (radius>39.) {
		vec3 stock = vec3(.92158, .61721, .31855);
		float beam = smoothstep(.27,.39,abs(local.x));
		float side = step(.43,abs(dot(n,vec3(.87,.64,-.08))));
		float etch = mix(1.,.04,dots);
		float cut = mix(1.,.46,dots);
		paint = mix(vec3(.02956, .01764, .01096),vec3(.17789, .0865, .0382),side) * etch;
		if (slot<.036) paint = mix(vec3(.01521, .01161, .00913),vec3(.68669, .41789, .19807),side)*etch;
		else if (slot>.5) paint = stock * (.69+.31*etch);
		else if (slot>.21) paint = mix(vec3(.38643, .21586, .09759),vec3(1., .81485, .50888),side)*cut;
		else if (slot>.09) paint = mix(vec3(.0865, .05286, .03434),vec3(.52712, .31399, .14126),side)*etch;
		if(slot<.036) paint = mix(paint,vec3(.39157, .23074, .11193),.33*dots*beam);
		paint = mix(paint,vec3(.51492, .28315, .13287),.08*(1.-smoothstep(-1.,8.,world.y)));
	} else if (masonry) {
		vec2 pier = (local.xy - vec2(0.,1.33))/vec2(5.85,3.54);
		float edge = length(pier);
		float brick = abs(fract(atan(pier.x, pier.y)*9.7)-.5);
		paint = mix(vec3(.0648, .0356, .02029), vec3(.11697, .06663, .0382), smoothstep(1.01,1.16,edge));
		paint = mix(paint, vec3(.40198, .26225, .13843), (1.-smoothstep(1.,1.09,edge))*smoothstep(.02,.06,brick));
		float strip = abs(fract((local.x + local.y)*2.) - .5);
		paint = mix(paint, vec3(.02217, .01298, .00913), (1.-smoothstep(.01,.21,strip))*.37);
		if (slot<.057) { paint = vec3(.05781, .0319, .02029); }
		float cap = smoothstep(5.03,5.08,local.y);
		paint = mix(paint, vec3(.05951, .0319, .01938), cap*.46);
		paint *= 1.-.53*dots;
	} else if (train) {
		paint = mix(vec3(.04374, .02315, .01229), vec3(.24228, .11697, .05781), shade);
		if(slot<.036) paint = vec3(.02624, .0137, .00802);
		else if(slot>.26) paint = mix(vec3(1., .68669, .33245), vec3(.7011, .21223, .03955), 1.-smoothstep(-.4,.15,local.y));
		else if(slot>.13) paint = vec3(1., .62396, .27468);
	} else if (radius < 29.) {
		paint = mix(vec3(.01521, .01033, .00802), vec3(.11193, .05951, .03071), shade);
		if(slot>.58) paint = vec3(1., .7991, .54572);
		else if(slot>.32) {
			float warn = step(.41,fract(local.x * 3. - local.y * 1.25));
			paint = mix(vec3(.0356, .0185, .00802), vec3(1., .39157, .0319), warn);
		} else if (slot>.22) paint = vec3(.38133, .19462, .08022);
		else if(slot>.105) paint = mix(vec3(.18447, .09306, .03955),vec3(.6105, .39676, .20508),shade);
		if (slot<.21) paint *= mix(.64,1.,smoothstep(0.,2.53,world.y)) * (1.-.19*dots);
	} else {
		if (slot>.35) paint = vec3(1., .76815, .28315);
		else if(slot>.20) paint = vec3(.57112, .25818, .06301);
		else if(slot>.11) paint = vec3(.22323, .12214, .05781);
	}
	float shadow = 1.-smoothstep(0.,6.,world.y);
	float gap = smoothstep(26.,35.,radius);
	paint = mix(paint, vec3(.7913, .47932, .23455), gap*(.004+.062*shadow));
	ALBEDO = paint;
}
