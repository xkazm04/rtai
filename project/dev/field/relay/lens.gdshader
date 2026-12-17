shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform float charge = .8;
uniform float damage = 0.;
uniform float roof;
uniform vec3 sun = vec3(-.69,.75,.44);
uniform float rush = 0.;
uniform float bank = 0.;
uniform float scan = 0.;
varying vec3 shell;
varying vec2 spindle;

void vertex() {
	shell = VERTEX / .085;
	// Offset the recessed spindle from the glass center as the tool rocks.
	vec3 eye = normalize(-MODELVIEW_MATRIX[3].xyz);
	spindle = vec2(dot(eye, normalize(MODELVIEW_MATRIX[0].xyz)), dot(eye, normalize(MODELVIEW_MATRIX[1].xyz))) * .376;
}

float band(float r, float d, float w) {
	return 1. - smoothstep(w, w + .017, abs(r - d));
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 sky = reflect(-VIEW, n);
	float fresnel = 1. - clamp(dot(VIEW, n), .0, 1.);
	vec2 p = shell.xy - spindle;
	float rad = length(p);
	float angle = atan(p.y, p.x);
	float turn = angle * 6. + scan;
	float lit = charge + .21 * rush;
	vec3 cell = mix(vec3(.015,1.58,1.32), vec3(2.4,.74,.032), bank);
	cell = mix(cell,vec3(2.1,.176,.045),max(damage,1.-smoothstep(.0,.21,charge)));
	// Collet with five steel lugs turned around the actual spindle.
	vec3 tint = mix(vec3(.002,.009,.031), vec3(.067,.119,.237), smoothstep(-.8,.89,p.y));
	float teeth = band(rad,.329,.073) * smoothstep(.166,.421,cos(turn));
	float white = band(rad,.183,.031) + step(rad,.048);
	float panel = abs(p.x)*.866 + abs(p.y)*.5;
	float hex = max(panel,abs(p.y));
	float bezel = band(hex, .261, .036);
	float edge = smoothstep(.688,.964,length(shell.xy));
	float lamp = pow(1. - min(1.,rad), 3.);
	tint += cell * (lamp * .594 + .19 * teeth + .78 * white) * (.33 + lit);
	tint += bezel * mix(vec3(.066,.121,.149),vec3(.034,.734,.728), smoothstep(.0,.17,p.y));
	tint += vec3(.88, 1., .86) * (white + band(rad,.411,.013)*.252) * (.68 + rush);
	tint += vec3(.022,.064,.091) * band(rad,.575,.138) * (.63 + .37 * cos(angle*7.+scan));
	tint *= 1. - .68 * edge;
	// Reflections of the waterline, the bright sky and overhead gantries.
	float wave = sky.y + sin(sky.x * 17.) * .017;
	float track = smoothstep(.165, .188, abs(sky.x + sky.z * .38 - .392));
	float light = smoothstep(.088, .132, wave) * (.14 + .86 * track);
	vec3 glass = mix(vec3(.003,.012,.052), vec3(.171,.401,.79),light);
	glass += vec3(.23,.41,.69) * band(wave,.094,.013) * track;
	glass += vec3(.86,.95,1.) * smoothstep(.79,.849,sky.y) * track * .51;
	float sunlit = dot(sky, normalize(sun));
	glass += vec3(1.,.98,.91) * (smoothstep(.892,.99,sunlit)*.372 + smoothstep(.927,.955,sunlit));
	vec2 top = p - vec2(-.231,.491) - .21 * (sun.xy - vec2(-.69,.75));
	float spot = length(top * vec2(.913,1.157));
	float gleam = 1. - smoothstep(.121,.15,spot);
	gleam += (1. - smoothstep(.021,.039,length(top - vec2(.18,-.087))));
	tint += vec3(.99,.97,.85) * gleam;
	tint += vec3(.23,.43,.69) * smoothstep(.713,.757,p.y + .344*p.x);
	float ceiling = band(p.y+.21*p.x,.61,.039) + band(p.y+.21*p.x,.54,.016);
	glass = mix(glass, glass * .23 + vec3(.621,.883,.998)*ceiling,roof);
	float detail = band(hex, .583, .062) * smoothstep(.171,.619,cos(turn+.913));
	tint *= 1. - .43*detail;
	vec3 reflection = glass * (.254 + .743*fresnel);
	tint += reflection + band(fresnel,.639,.037)*vec3(.111,.164,.186);
	tint += vec3(.68,.87,1.) * band(fresnel,.87,.047);
	ALBEDO = tint + rush * cell * lamp * .4;
}
