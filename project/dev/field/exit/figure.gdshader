shader_type spatial;
render_mode cull_disabled;
uniform sampler2D patina : source_color, filter_linear_mipmap,repeat_enable;
varying float identity;
varying vec3 local;
varying vec4 actor;
uniform float time;
uniform bool cheering;
uniform bool stands;
void vertex() {
	identity = fract(sin(dot(MODEL_MATRIX[3].xz,vec2(.781,.991)))*1367.);
	local = VERTEX;
	actor = INSTANCE_CUSTOM;
	if(cheering) {
		float beat = time*(3.46+identity*4.76) + MODEL_MATRIX[3].z*2.7;
		float wave = smoothstep(.33,.56,abs(VERTEX.x)) * smoothstep(1.24,1.51,VERTEX.y);
		float y = VERTEX.y;
		VERTEX.y += wave*sin(beat+VERTEX.x)*.104;
		VERTEX.z += wave*cos(beat*.821)*.155;
		VERTEX.x += .048 * y * sin(beat);
		VERTEX.y += smoothstep(.49,1.42,y)*.117*max(0.,cos(beat));
	}
	if(!stands && UV2.x>14.5) {
		float gust = sin(time*13.4-UV2.y*.42+VERTEX.y*8.15);
		float weight = smoothstep(.15,.83,VERTEX.y-.42*VERTEX.z);
		VERTEX.z -= weight*weight*(.073+.064*gust+actor.z*.167);
		VERTEX.x += weight*gust*.074;
	}
}
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment() {
	vec3 base = COLOR.rgb;
	float material = round(UV2.x);
	float key = dot(NORMAL, normalize(vec3(-.57,.82,.59)));
	float grazing = 1.-max(0.,dot(NORMAL,VIEW));
	vec3 rose = vec3(.96,.106,.254);
	vec3 gold = vec3(1.,.51,.157);
	vec3 ice = vec3(.148,.612,1.);
	vec3 hue = mix(rose,gold,smoothstep(-.2,.72,NORMAL.x));
	float rim = smoothstep(.37,.84,grazing);
	float glow = material==4. ? 1.43 : .0;
	float gloss = material==2. || material==3. ? .243 : .539;
	float energy = stands ? .419 : 1.096;
	float metal = material==2. ? .83 : .0;
	vec3 fill = base * energy;
	vec3 edge = hue*(.132*pow(max(0.,key),6.)+.276*rim);
	if(stands){
		float chance = .5+.5*sin(identity*23.);
		vec3 back = mix(gold,ice,chance);
		fill *= mix(vec3(1.,.428,.372),vec3(.613,.86,1.),identity);
		edge = back*(.018+.283*rim)*(.53+.33*chance)*smoothstep(.028,.72,NORMAL.y+.325);
	} else {
		vec2 cloth = vec2(local.x+.382*local.z,local.y+.514*local.z);
		vec3 grain = texture(patina,cloth*2.17).rgb;
		float rolloff = 1.-smoothstep(8.,22.,length(VERTEX));
		fill *= mix(vec3(.937),vec3(.711)+grain*.37,rolloff);
		if(material==11.) {
			fill *= mix(vec3(.671,.941,1.),vec3(1.124,.71,.813),actor.y);
			metal=.27;
			gloss=.391;
		} else if(material==12.) {
			vec2 stitch = vec2(UV.x*32.+local.y*29.,UV.x*32.-local.y*29.);
			vec2 w = fwidth(stitch);
			vec2 grid = smoothstep(vec2(.292),vec2(.449),abs(fract(stitch)-.5));
			float fade = 1.-smoothstep(.18,.67,max(w.x,w.y));
			fill *= .916-.66*max(grid.x,grid.y)*fade;
		} else if(material==13.) {
			vec2 glitter = vec2(UV.x*47.,local.y*44.);
			float cell = hash(floor(glitter));
			float light=smoothstep(.86,.954,cell);
			fill *= .687 + .39*cell;
			edge += light*rose*.713*rolloff;
			gloss=.36;
			metal=.471;
		} else if(material==15.) {
			float barba = sin(UV.y*197.+abs(UV.x-.5)*17.);
			fill *= .786 + .15*barba*rolloff;
		} else if(material==7.) {
			gloss=.387;
			metal=.14;
		}
	}
	ALBEDO = fill;
	EMISSION = edge + base * glow + fill * (stands ? .05 : .209);
	ROUGHNESS = gloss;
	METALLIC = metal;
}
