shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform float damage;
uniform vec3 sun = vec3(-.69,.75,.44);
uniform float roof;
uniform float pulse;
uniform vec4 tether;
uniform bool ionized;
varying vec3 local;

// Paint noise sticks to each independently moving casting, never to the screen.
float freckles(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void vertex() {
	local = VERTEX;
}

vec3 enamel(vec3 color, float dark) {
	vec2 p = (local.xy + local.z * vec2(.73,.41)) * 267.;
	float speck = freckles(floor(p));
	float stain = freckles(floor(p*.47 + speck*.21));
	float wear = smoothstep(.878,.99,speck*.52 + stain*.48);
	float score = freckles(floor(vec2(p.x*.317,(p.y+p.x*.173)*1.6)));
	wear = max(wear,smoothstep(.979,.999,score)*.62);
	vec3 chip = mix(vec3(.185,.076,.031),vec3(.236,.249,.32),dark);
	float texture_fade = 1. - smoothstep(.46,2.1, length(fwidth(p)));
	vec3 base = mix(color,chip,wear * .76 * texture_fade);
	float fleck = .956 + .044 * stain + .027 * speck;
	return base * mix(1.,fleck,texture_fade);
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 n = normalize(NORMAL);
	float dark = 1. - smoothstep(.134,.298,c.r);
	float lamp = step(.93,c.g);
	vec3 base = enamel(c,dark);
	float rim = 1. - max(0.,dot(n,VIEW));
	float key = dot(n,normalize(sun));
	float fill = smoothstep(-.58,.12,n.y);
	float line = smoothstep(.15,.23,key);
	float up = smoothstep(.56,.64,key);
	float sky = clamp(.284+.36*fill+.24*line+.184*up,0.,1.129);
	vec3 cold = vec3(.644,.719,1.02);
	vec3 hot = vec3(1.,.959,.86);
	vec3 light = mix(cold,hot,clamp(.17+.51*line+.25*fill,0.,1.));
	vec3 shade = base*sky*light;
	float bounce = smoothstep(.36,.86,rim)*smoothstep(-.09,.45,n.y);
	float edgelight = smoothstep(.54,.63,rim)*(1.-smoothstep(.661,.81,rim));
	vec3 reflection = reflect(-VIEW,n);
	float flash = dot(reflection,normalize(sun + vec3(.43,.128,-.08)));
	float spec = smoothstep(.827,.91,flash)*.146 + smoothstep(.959,.99,flash)*.69;
	float slant = reflection.x + .51*reflection.y;
	float stripe = 1. - smoothstep(.032,.21,abs(slant-.469));
	shade += spec*hot*(1.-.674*dark) + vec3(.39,.65,.92)*stripe*(.089-.018*dark);
	shade += vec3(.061,.108,.192)*bounce + edgelight*vec3(.044,.045,.056);
	shade += vec3(.037,.022,.009) * smoothstep(.4,.6,-n.y) * dark;
	shade *= 1. - .64*smoothstep(.79,.99,rim);
	float inspection = .5 + smoothstep(.51,.68,n.y) * .32;
	shade = mix(shade,shade*vec3(.474,.648,.891) * inspection + vec3(.023,.037,.164)*bounce,roof);
	float hit = .031+.172*max(0.,dot(n,normalize(vec3(-.13,.77,-.32)-VERTEX)));
	shade += hit*pulse*(ionized?vec3(1.,.57,.039):vec3(.023,.87,1.));
	shade += vec3(.81,.057,.006)*damage*(.71*rim+.182);
	// The last relay lights the palm as the rings come within reach.
	vec3 to_core = tether.xyz - VERTEX;
	float glint = max(.0, dot(to_core, n)/max(.0001,length(to_core)));
	float receive = 1.-smoothstep(.013, .063, length(to_core));
	shade += vec3(.014,.336,.369) * (.174+.826*glint) * receive * tether.w;
	vec3 window = mix(c,c*vec3(1.13,.77,.39),step(.88,c.r));
	float glass = smoothstep(.56,.84,abs(n.x - n.y*.38));
	ALBEDO = shade + (window*(.91+.49*glass) + .322*spec)*lamp;
}
