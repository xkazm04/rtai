shader_type spatial;
render_mode unshaded;
uniform float run;
instance uniform float hide = 0.;
uniform sampler2D rust : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 local;
varying vec3 realpos;

float speck(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void vertex(){
	local = VERTEX;
	realpos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment() {
	if(hide > 0.) {
		float threshold = fract(52.982 * fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
		if (threshold < hide) { discard; }
	}
	vec3 paint = COLOR.rgb;
	vec2 p = local.xy + vec2(.23,.71)*local.z;
	float chip = speck(floor(p*61.))*.56 + speck(floor(p*13.))*.44;
	float n = speck(floor(p*211.));
	float pit = smoothstep(.73,.93,chip+.17*n);
	float scratch = step(.895,speck(floor((p + p.yx*vec2(.17,1.22))*vec2(23.,240.))));
	float detail = 1.-smoothstep(.007,.03,length(fwidth(p)));
	vec2 sheet = (local.xy+local.z*vec2(.371,.793))*.398;
	vec3 wear = texture(rust,sheet).rgb;
	vec3 steel = mix(paint, vec3(.034,.009,.014), (pit+.35*scratch)*detail);
	steel *= clamp(wear*vec3(1.35,1.71,2.19)+.13,vec3(.17),vec3(1.38));
	vec3 norm = (INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz;
	float key = dot(NORMAL,normalize(vec3(.428,.845,.46)));
	float edge = 1.-max(dot(VIEW,NORMAL),0.);
	float wet = smoothstep(.05,.4,norm.y);
	float light = sin(dot(realpos,vec3(.319,.16,.241)));
	float stripe = smoothstep(.81,.98,sin(local.x*8.+local.y*2.+run+norm.x*3.+wear.g));
	vec3 pink = vec3(1.,.026,.321);
	vec3 gold = vec3(1.,.39,.082);
	vec3 tint = mix(pink,gold,smoothstep(-.4,.51,light+NORMAL.x));
	vec3 ink = steel*(vec3(.127,.083,.176)+vec3(.626,.391,.357)*smoothstep(-.19,.57,key));
	ink += tint * (.047 + .227 * stripe) * (.13+wet) * (.6+n*.4);
	ink += vec3(.49,.32,.16) * smoothstep(.49,.81,wear.g) * smoothstep(.02,.53,key);
	ink += tint * smoothstep(.39,.84,edge)*.384;
	ink += vec3(.312,.21,.126)*smoothstep(.42,.53,edge)*(1.-smoothstep(.56,.61,edge));
	ink *= 1.-.78*smoothstep(.86,.95,edge);
	float lamp = step(.948,paint.r) * (1.-step(.029,paint.g));
	float luminous = step(.91,paint.g);
	if(paint.b > .15 && paint.r < .022 && paint.g < .064){
		ink = mix(vec3(.016,.006,.034), vec3(.047,.154,.246), wet);
		ink += vec3(.167,.081,.214)*stripe;
		ink += tint*.314*edge;
	}
	ink += lamp*vec3(3.21,.061,.033)+luminous*paint*2.7;
	ALBEDO = mix(ink,vec3(.152,.028,.088),smoothstep(42.,122.,length(VERTEX)));
}
