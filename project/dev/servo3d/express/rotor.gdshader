shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float side = 1.;

// Taper both ends of each painted streak. Use angular phase for a crisp hooked leading edge.
float stroke(float a,float r,float width,float length_) {
	float k = clamp(a / length_,0.,1.);
	float size = width * sqrt(k)*(1.-pow(k,9.));
	float edge = max(.001,fwidth(r));
	float rim = abs(r-k*.065+k*k*.08);
	return (1.-smoothstep(max(0.,size-edge),size+edge,rim)) * smoothstep(0.,edge,size);
}

void fragment() {
	vec2 p = (UV-.5)*3.42;
	float a = atan(p.y*side,p.x) / TAU;
	float r = length(p);
	float main_arc = stroke(fract(a),r-1.255,.083,.46);
	float echo = stroke(fract(a+.135),r-1.365,.018,.31);
	float back = stroke(fract(a+.45),r-1.206,.031,.24);
	float tip = stroke(fract(a+.31),r-1.315,.026,.057);
	float spark = stroke(fract(a+.44),r-1.391,.027,.077) + stroke(fract(a+.43),r-1.309,.022,.088);
	float blades = smoothstep(.34,.36,r) * (1.-smoothstep(.939,.953,r));
	float glints = smoothstep(.035,.48,fract(4.*a-.096*r)) * (1.-smoothstep(.48,.97,fract(4.*a-.096*r)));
	float spokes = .003 + pow(fract(a*12.+.73*r),3.)*.063;
	vec3 steel = vec3(.021,.025,.048) + spokes + glints*vec3(.363,.286,.274);
	vec3 wind = vec3(1.81,1.63,1.47) - main_arc*vec3(.63,.61,.41);
	ALBEDO = mix(mix(wind,vec3(3.2,.37,.036),spark),steel,blades);
	ALPHA = .72 * main_arc + .84 * echo + .58 * back + tip + .82 * blades + spark;
}
