shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform float clock=0.;
void fragment(){
	float v=UV.y;
	float u=abs(UV.x*2.-1.);
	float n=sin(v*34.-clock*4.)*.03+sin(u*28.+clock*2.)*.029;
	float bow=abs(u-.241-.778*v-n);
	float ridge=1.-smoothstep(.0,.016+.238*v,bow);
	float haze=1.-smoothstep(.05,.335,u-.46*v); 
	ALBEDO=vec3(.62,.85,1.);
	ALPHA=(.63*ridge+.23*haze)*(1.-smoothstep(.39,1.,v))*smoothstep(.013,.18,v);
}
