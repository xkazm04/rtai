shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec2 world;
uniform float beat;
void vertex() { world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz; }
void fragment() {
	vec2 uv=world*vec2(.31,1.17);
	float r = sin(uv.y*5.4+sin(uv.x*4.+beat)+beat)*.6+cos(uv.x*6.+uv.y*4.+beat*.7)*.4;
	float f = smoothstep(.883,.948,r)*(1.-smoothstep(.043,.39,length(fwidth(uv))));
	vec3 sea=mix(vec3(.004,.56,.792),vec3(.006,.157,.593),smoothstep(3.,74.,length(world)));
	ALBEDO = sea+vec3(.75,.83,.797)*f+sea*r*.13;
}
