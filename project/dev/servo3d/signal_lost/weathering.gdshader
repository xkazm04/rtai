shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;

uniform float flash = 0.;
uniform float powered = 0.;
uniform bool rotor = false;
uniform bool rack = false;
uniform bool dark = false;
uniform bool quad = false;
uniform float time;
uniform float bay_state;
uniform float texels = 34.;

varying vec3 paint;
varying vec3 up;
varying vec3 local;

float hash(vec3 p) {
	p = fract(p*vec3(.1031,.1027,.0983));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

vec3 cargo(vec3 p) {
	// Each row of launch lamps reads as a countdown, even when the reticle is off screen.
	vec2 cell = round(p.xy / vec2(.84,.70));
	vec2 tile = abs(p.xy - cell * vec2(.84,.70));
	if (p.z < .34 || tile.x > .34 || tile.y > .264 || bay_state < 0.) {
		return vec3(0.);
	}
	float progress = (cell.y+1.)/3.;
	float lamp = bay_state > progress ? 1. : .31 + .076*cos(3.1*time+cell.x+cell.y);
	vec3 orange = vec3(1.86,.284,.008);
	float slot = step(tile.x,.135)*step(tile.y,.048);
	float bounce = exp(-12.*length(tile));
	return orange*lamp*(slot+.37*bounce);
}

void vertex(){
	paint = COLOR.rgb;
	local = VERTEX;
	up = normalize(MODEL_NORMAL_MATRIX*NORMAL);
}

void fragment(){
	vec3 p = floor(local*texels + .576);
	float n = hash(p);
	float patina = hash(floor(p*.45))*.31 + n*.69;
	float rim = smoothstep(.57,.84,1.-dot(NORMAL,VIEW));
	float sky = smoothstep(-.9,.9,up.y);
	vec3 chip = mix(vec3(.186,.122,.085),vec3(.055,.041,.029),n);
	vec3 body = paint * vec3(1.,.98,.91);
	body = mix(body,chip,step(.718,patina)*.87);
	body *= (.772+.354*n);
	float uv_line = step(.976,patina);
	body += vec3(.103,.087,.07)*uv_line;
	ALBEDO = body;
	vec3 fill = mix(vec3(.114,.112,.091),vec3(.376,.59,.471),sky);
	EMISSION = body*fill + vec3(.001,.006,.003);
	EMISSION += rim * smoothstep(.26,.64,up.y+up.x*.39) * vec3(.143,.425,.24);
	EMISSION += (paint.r > .9 ? vec3(3.42,.438,.013) : vec3(.02,2.1,1.39))*step(.91,paint.g);
	if (rack) {
		EMISSION += cargo(local);
	}
	if (quad) {
		vec2 blades = abs(local.xz)-vec2(.431,.32);
		float span = length(blades);
		if (span < .195 && span > .101 && local.y > .04) {
			float blur = fract(atan(blades.x,blades.y)*.47746+time*8.);
			EMISSION += vec3(1.92,.351,.015)*pow(blur,2.);
		}
	}
	if(rotor){
		float r = length(local.xz);
		if (r > .34 && r < .961 && abs(local.y-.27)<.061) {
			float s = fract(atan(local.z,local.x)*.63661977 + r*.33);
			float fan = pow(ceil(s*11.) / 11.,6.1)*smoothstep(.33,.51,r);
			ALBEDO = vec3(.004,.012,.008);
			EMISSION = vec3(.002,.009,.006) + vec3(1.78,.251,.005)*fan*float(!dark);
		}
		if (r < .293 && local.y>.31) {
			ALBEDO = vec3(.04,.034,.018);
			EMISSION = vec3(.01,.014,.006)+vec3(.852,.137,.004)*step(.224,r)*float(!dark);
		}
	}
	EMISSION += flash*vec3(1.,.69,.264) + powered*vec3(.031,1.6,.65)*(.14+rim);
}

void light() {
	float l = dot(NORMAL,LIGHT);
	float band = step(.05,l)*.33 + step(.58,l)*.23;
	DIFFUSE_LIGHT += ATTENUATION*band*vec3(1.,.795,.576);
}
