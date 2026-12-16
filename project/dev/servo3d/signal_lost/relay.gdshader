shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float time;
uniform float alarm;
uniform bool dish;
varying vec4 tint;
varying vec3 normal_world;
varying vec3 p;
varying vec3 meter;

float hash(vec3 pos) {
	pos = fract(pos*vec3(.1031,.1027,.0983));
	pos += dot(pos,pos.yzx+33.33);
	return fract((pos.x+pos.y)*pos.z);
}

void vertex(){
	tint = COLOR;
	normal_world = normalize(MODEL_NORMAL_MATRIX*NORMAL);
	p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	meter = VERTEX * vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),
			length(MODEL_MATRIX[2].xyz));
}

void fragment(){
	vec3 material = dish ? vec3(.022,.048,.045) : tint.rgb;
	float n = hash(floor(meter*16.+.06));
	float g = hash(floor(meter*2.+.06))*.6+n*.4;
	float f = dot(normal_world,vec3(.5,.8,.42));
	float d = length(VERTEX);
	float haze = smoothstep(18.,76.,d);
	float opacity = 1.-exp(-.011*max(d-23.,0.));
	vec3 air = vec3(.044,.436,.254)*exp(-.09*max(0.,p.y));
	vec3 c = material*(.36+max(f,0.)*.6)*vec3(.85,1.,.89);
	if (!dish && tint.a > .62 && tint.a < .88) {
		c *= mix(.07,1.,step(.5,fract((meter.x+meter.y+meter.z)*1.57)));
	}
	c *= (.71+.43*n+g*.18);
	c = mix(c,vec3(.108,.047,.021),step(.83,g)*.5);
	c = mix(c, c*vec3(.18,.50,.32),smoothstep(24.,62.,d));
	c = mix(c,air,max(haze*.56,opacity));
	if (!dish && tint.a < .38) {
		float beat = .5+.5*cos(time*2.7 + p.x*.08 + alarm*1.1);
		c = vec3(3.2,.428,.03)*(.76+.57*beat)*mix(1.,.35,haze);
		c *= mix(vec3(1.),vec3(2.14,.47,.23),alarm);
	}
	ALBEDO=c;
}
