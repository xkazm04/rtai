shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform vec2 contact;
uniform vec4 flow;
uniform sampler2D stone : repeat_enable, filter_linear_mipmap;
varying vec4 lit;

void vertex() {
	vec3 id = INSTANCE_CUSTOM.xyz;
	float side = 2.*INSTANCE_CUSTOM.w - 1.;
	float time = fract(flow.w*(3.25 + .92*id.y) + id.x);
	float rate = .543*id.y+.457*id.z;
	float splash = smoothstep(.124,.393,textureLod(stone,(contact+vec2(1.41*side,-1.7))*vec2(.1161,.083),3.7).r);
	float speed = .68*flow.x+.464;
	float wet = (.33+.71*splash)*flow.x;
	float weight = mix(.8,1.31,rate);
	float reach = (1.36 + id.y*2.35)*speed;
	float spread = (id.z*.914-.093)*side + flow.y*.842;
	float height = (.181 + .452*rate)*weight*speed;
	vec3 position = vec3(.32*side*(id.y-.5)+spread*time,4.*height*time*(.931-time),reach*time);
	vec3 tangent = normalize(vec3(spread,4.*height*(.931-2.*time),reach));
	vec3 width = normalize(cross(tangent,vec3(.048,.863,.237)));
	float streak = (.081+.33*id.x)*(.84+flow.x*.39);
	vec3 drip = VERTEX.x*width*(.013+.032*id.z)+VERTEX.y*tangent*streak;
	VERTEX = position + drip;
	float fade = smoothstep(.012,.138,time)*(1.-smoothstep(.19,.924,time));
	vec3 blue = vec3(.247,.369,.498);
	vec3 red = vec3(.834+.347*flow.z,.141,.064);
	vec3 tint = mix(blue,red,(1.-smoothstep(.31,.973,time))*id.z);
	lit = vec4(tint,fade*wet*(.167+.681*id.x*id.x));
}

void fragment() {
	vec2 uv = UV*2.-1.;
	float bead = 1.-smoothstep(.081,.972,dot(uv,uv));
	ALBEDO = lit.rgb;
	ALPHA = lit.a*bead;
}
