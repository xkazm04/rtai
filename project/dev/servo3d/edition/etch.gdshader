shader_type spatial;
render_mode unshaded;
uniform float flash = 0.0;
uniform float powered = 0.0;
instance uniform bool rotor = false;
varying vec3 local;
varying vec3 n;

void vertex() {
	local = VERTEX;
	n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

// Fade the cut before it is narrower than one pixel.
float gouge(float k) {
	float w = fwidth(k);
	float cut = smoothstep(-.51, .21, sin(k));
	return mix(cut, .6, smoothstep(1.0, 3.1, w));
}

float dust(vec3 p) {
	p = fract(p*.1031);
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

void fragment() {
	vec3 c = COLOR.rgb;
	float back = dot(n, normalize(vec3(1.,.65,-.36)));
	float lit = smoothstep(-.46, -.34, back)*.49+smoothstep(.38, .44, back)*.51;
	float h = dot(local, vec3(117.,71.,-83.));
	float line = gouge(h+.37*sin(7.*local.y));
	float wear = dust(floor(local*104.));
	float plate = smoothstep(.02,.62,c.r);
	float value = mix(.007,.59,plate) * (.44+.65*lit) * mix(.53,1.14,line);
	float rim = smoothstep(.66,.93,1.-max(0.,dot(NORMAL,VIEW)));
	vec3 paint = vec3(value+rim*(.17+.11*line));
	bool yellow = c.b < .08 && c.r > .9 && c.g > .21;
	bool collar = c.b < .08 && c.r > .9 && c.g < .18;
	// Reserve the slotted visor and scanner warnings for the hottest orange.
	if (yellow || collar) {
		vec3 spot = yellow ? vec3(1.,.64,.083) : vec3(1.,.133,.008);
		paint = spot * (.55+.41*lit)*mix(.77,1.,line);
	}
	if (rotor) {
		float r = length(local.xz);
		float a = atan(local.x,local.z);
		float spokes = pow(.5+.5*cos(3.*a+1.6*r),3.);
		float cut = gouge(r*125.);
		float fan = mix(.016,.316,spokes)*(.44+.51*cut);
		float boundary = smoothstep(.89,.99,r);
		float disc = (1.-boundary)*smoothstep(.29,.38,r)*step(.244,local.y);
		paint = mix(paint,vec3(fan),disc);
	}
	float fine = 1.-smoothstep(.007,.035,length(fwidth(local)));
	paint *= 1.-smoothstep(.91,.966,wear)*fine*.84;
	if (c.g > .91) {
		paint = c.b>.45 ? vec3(.01,1.,.76) : vec3(1.,.28,.006);
	}
	paint += vec3(.0,.54,.48)*powered*(.14+rim*.59+.64*plate);
	// A hot bevel and bright plate preserve the dark openings during hit-stop.
	float reflectance = smoothstep(.015,.39,c.r);
	float stamp = .65*reflectance+.28*rim+.07*line;
	vec3 glint = mix(vec3(.86,.43,.127),vec3(1.),reflectance);
	ALBEDO = mix(paint, glint, flash*stamp);
}
