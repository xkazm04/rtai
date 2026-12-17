shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;

uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform vec2 bank = vec2(.0);
uniform float clock = .0;
uniform float surge = .0;
uniform float motion = 1.;
varying vec3 wing;
varying float pressure;

// Input is signed span, vapour layer and chord. Use MailWing's leading
// edge and taper while letting the sheets peel up in a tight turn.
void vertex() {
	float u = abs(VERTEX.x);
	float s = sign(VERTEX.x);
	float v = VERTEX.z;
	float layer = VERTEX.y;
	wing = VERTEX;
	float gust = .42 * abs(bank.x) + .27 * max(.0,bank.y) + surge * .81;
	pressure = (.267 + gust) * motion;
	float eddy = sin(17.3 * u - 3.76 * v + clock * 5.94 + s) * .035;
	float height = (.067 + layer * .311 + pressure * .278) * sin(v * 2.71);
	VERTEX.x = s*(.631 + u * 5.109 + .131 * v * v);
	VERTEX.z = -2.31 + u * 3.952 + v * (1.243 + 1.64 * (1. - u) + .424 * gust);
	VERTEX.y = .163 + u*.038 + .066*layer + height + v * eddy;
}

void fragment() {
	float u = abs(wing.x);
	float v = wing.z;
	float layer = wing.y;
	float k = v - clock * (2.43 + .592 * layer);
	vec2 uv = vec2(wing.x * 2.87 + .117 * layer, k * .414);
	float swirl = texture(grain,uv).r - .47;
	float filament = texture(grain,vec2(uv.x*2.761 + swirl*.113,k*.184)).g;
	float trail = smoothstep(.381,.73, filament+.247*swirl);
	float span = smoothstep(.24,.56,u) * (1. - smoothstep(.936,1.,u));
	float bridge = smoothstep(.0,.148,v) * (1.-smoothstep(.211,.918,v + .162 * swirl));
	float edge = 1. - smoothstep(.017,.313,abs(v+.171*swirl-.091));
	float curl = bridge * trail * (.321 + .58*pressure);
	float light = (curl + .613 * edge * (filament*.79+.34));
	ALBEDO = vec3(.691,.822,1.176);
	ALPHA = span * light * pressure * (.393 - .149 * layer);
}
