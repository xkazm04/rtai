shader_type spatial;
render_mode cull_disabled;
varying vec3 world;
varying vec3 local;
varying vec3 axis;
uniform sampler2D city : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D brick : source_color, filter_linear_mipmap, repeat_enable;
uniform float time;
instance uniform float variation = 0.;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	local = VERTEX;
	axis = NORMAL;
}
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment() {
	float role = round(UV2.x);
	vec2 pos = vec2(abs(axis.z)>.38 ? local.x : local.z,local.y);
	vec3 base = COLOR.rgb;
	vec3 lit = vec3(.0);
	float smoothness = .0;
	if(role==3.) {
		vec2 pane = pos*vec2(.72,.387);
		vec2 cell = floor(pane)+vec2(variation*83.);
		vec2 uv = fract(pane);
		vec2 edge = abs(uv-.5);
		float power = hash(cell);
		float daylight = hash(floor(cell*vec2(.247,1.)));
		vec2 mask = 1.-smoothstep(vec2(.309,.26),vec2(.398,.341),edge);
		float window = mask.x*mask.y;
		float blind = .5+.5*step(.127,fract(uv.y*6.));
		float strip = 1.-smoothstep(.415,.461,edge.x);
		float shade = .5+.58*step(uv.y,fract(power*337.));
		float light = window*max(.027,smoothstep(.586,.877,power*.76+daylight*.32));
		vec3 hue = mix(vec3(1.,.493,.158),vec3(.317,.637,.841),smoothstep(.36,.86,daylight));
		vec3 cloud = textureLod(city,vec2(variation+pos.x*.016,.271+pos.y*.003),1.3).rgb;
		lit = hue*light*blind*shade*(.417+.87*daylight);
		lit += cloud*window*.161;
		base *= .237+.191*(1.-strip)+.17*step(.488,edge.y);
		smoothness = .46;
	} else if(role==4.) {
		lit = base * (1.147+.626*variation);
	} else if (role==8.) {
		lit = base*(2.1+1.94*sin(variation*73.+time*4.86));
	} else {
		vec3 mortar = texture(brick,pos*vec2(.083,.121)).rgb;
		base *= mortar*.911+vec3(.15,.16,.231);
		vec3 pool = mix(vec3(.073,.057,.127),vec3(.412,.178,.043),variation);
		lit = pool*smoothstep(.6,.827,sin(local.y*.41+1.97))*.16;
	}
	float height = smoothstep(19.,69.,local.y);
	vec3 rim = mix(vec3(.126,.04,.058),vec3(.037,.129,.19),variation);
	float haze = .473 + .473*sin(variation*18.+world.x*.31);
	ALBEDO = base*.664;
	ROUGHNESS = .762-smoothness;
	METALLIC = .29;
	EMISSION = lit + rim*height*haze*.141;
}
