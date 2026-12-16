shader_type spatial;
render_mode unshaded, cull_disabled;
uniform bool small = false;
uniform float spin = 0.;
void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p);
	float a = atan(p.y,p.x);
	float k = r*167. + 1.4*sin(11.*r+2.*a);
	float hatch = mix(smoothstep(.07,.59,sin(k)),.44,smoothstep(.8,2.7,fwidth(k)));
	float sector = .5+.5*cos(a*4.+1.8*r+.044*sin(k));
	float edge = smoothstep(.29,.375,r)*(1.-smoothstep(.82,.96,r));
	if (r>.939 || (!small && r<.286)) discard;
	vec3 stock = vec3(1., .7991, .57112);
	vec3 ink = vec3(.01229, .00913, .0075);
	float sheen = pow(sector,4.)*edge;
	float score = (1.-smoothstep(.012,.036,abs(r-.879))) * (.26+.65*sector);
	ALBEDO = mix(ink,stock,(sheen+.5*score)*(.13+1.29*hatch));
	if (small) {
		float blade = .5+.5*cos(3.*a+spin+1.6*r);
		if (r>.195 && r<.84 && blade<.23) discard;
		float glint = smoothstep(.34,.82,blade)*(.13+.74*hatch);
		ALBEDO = mix(ink,stock,step(.18,r)*glint);
	}
}
