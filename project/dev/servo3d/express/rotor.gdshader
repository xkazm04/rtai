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
	float main_arc = stroke(fract(a),r-1.27,.101,.493);
	float echo = stroke(fract(a+.135),r-1.408,.021,.36);
	float back = stroke(fract(a+.45),r-1.249,.041,.294);
	float tip = stroke(fract(a+.31),r-1.315,.026,.057);
	float spark = stroke(fract(a+.44),r-1.383,.037,.089) + stroke(fract(a+.43),r-1.298,.028,.096);
	spark += stroke(fract(a+.81),r-1.304,.027,.059);
	spark += stroke(fract(a+.817),r-1.374,.016,.034);
	float blades = smoothstep(.34,.36,r) * (1.-smoothstep(.939,.953,r));
	float glints = smoothstep(.035,.48,fract(4.*a-.096*r)) * (1.-smoothstep(.48,.97,fract(4.*a-.096*r)));
	float spokes = .003 + pow(fract(a*12.+.73*r),3.)*.063;
	vec3 steel = vec3(.015,.018,.031) + spokes + glints*vec3(.47,.371,.36);
	vec3 wind = vec3(1.81,1.63,1.47) - main_arc*vec3(.63,.61,.41);
	ALBEDO = mix(mix(wind,vec3(4.5,.51,.025),spark),steel,blades);
	ALPHA = min(1.,.78 * main_arc + .84 * echo + .65 * back + tip + .87 * blades + spark);
}
