shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
#include "res://dev/servo3d/night/noise.gdshaderinc"
uniform float time_s;
varying vec4 tint;

void vertex() {
	// Quad zero is a complete curtain beneath a spinning fan. The remaining small
	// billboards arc back up into its own slipstream, outwards from the contact patch.
	float id = float(INSTANCE_ID);
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 center = MODEL_MATRIX[3].xyz;
	vec3 up = vec3(0.,1.,0.);
	if (id < .5) {
		VERTEX = (VERTEX.y+.5)*up*max(center.y,.09) + right*VERTEX.x*3.1 - center.y*up;
		tint = vec4(.53,.72,1.,-.28);
	} else {
		float offset = hash(vec2(id,.6));
		float offset2 = hash(vec2(id,3.8));
		float phase = fract(offset+time_s*(2.3+offset2*.63));
		float a = offset2*TAU;
		vec3 path = vec3(sin(a),0.,cos(a));
		float speed = hash(vec2(id,7.4));
		float travel = phase*(.55+speed*.93);
		float rise = (1.-phase)*phase*(.33+.36*speed);
		vec3 drift = path*(.08+travel)+up*(rise-center.y+.018);
		VERTEX = drift+right*VERTEX.x*.027+up*VERTEX.y*.046;
		tint = vec4(.61,.75,1.,(.29+.29*speed)*(1.-phase));
	}
}
void fragment() {
	vec2 uv = UV - .5;
	ALBEDO = tint.rgb;
	if (tint.a < .0) {
		vec2 q = vec2(uv.x*2.,uv.y);
		float width = mix(.36,1.,UV.y);
		float curtain = (1.-smoothstep(.0,width,abs(q.x))) * smoothstep(.0,.42,UV.y);
		float foam = grain(q*vec2(4.,3.)-vec2(.3,1.34)*time_s)*.58
			+ grain(q*vec2(12.,9.)+vec2(-.21,-.57)*time_s)*.42;
		ALPHA = -tint.a*curtain*smoothstep(.22,.96,foam);
	} else {
		ALPHA = tint.a * (1.-smoothstep(.0,.5,length(uv)));
	}
}
