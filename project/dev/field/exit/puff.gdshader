shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
instance uniform float age = 0.;
instance uniform float index = 0.;
uniform sampler2D mist : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = UV*2.-1.;
	float axis = sign(sin(1.727*index));
	p.x += axis*.44*p.y;
	p.y += .14*sin(index+p.x*4.+age*3.);
	float swirl = (.58+age)*exp(-dot(p,p)*2.43);
	vec2 q = p+vec2(-p.y,p.x)*swirl;
	vec2 coord = q*vec2(.342,.273)+vec2(.139,.061)*index;
	float a = texture(mist,coord+vec2(.082,-.06)*age).r;
	float b = texture(mist,coord*1.52-vec2(.024,.331)*age).g;
	float c = texture(mist,coord*.42+vec2(.061,-.19)*age).b;
	float drift = smoothstep(.074,.41,.42*a+.22*b+.48*c);
	float mass = 1.-smoothstep(.0,.936,length(p*vec2(.886,1.14))-.17*(drift-.52));
	vec3 back = mix(vec3(.114,.162,.232),vec3(.368,.343,.337),a);
	vec3 warm = vec3(.67,.086,.057)*smoothstep(.22,.84,UV.y)*(1.-age);
	ALBEDO = back+warm;
	ALPHA = drift*mass*(1.-smoothstep(.18,1.,age))*.751;
}
