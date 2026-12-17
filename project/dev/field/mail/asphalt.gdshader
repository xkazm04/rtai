shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float clock=0.;
varying vec3 world;
float hash(vec2 p) {
	vec3 z=fract(p.xyx*vec3(.1031,.11369,.13787));
	z+=dot(z,z.yzx+19.19);
	return fract((z.x+z.y)*z.z);
}
void vertex() { world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	float a=world.z*TAU/920.;
	float x=world.x+8.-13.*sin(2.*a+.8)+5.*sin(4.*a);
	float lane=abs(x)/4.21;
	float n=hash(floor(world.xz*vec2(17.,8.)));
	float wet=.537+.189*sin(world.z*.311+x*.66)+.247*n;
	float ripple=sin(world.z*13.+x*7.+clock)*.037;
	float spec=pow(abs(cos(x*2.76+sin(world.z*.21)*.13)),3.)*wet;
	float lane_light=1.-smoothstep(.013,.031+fwidth(lane),abs(fract(lane+.5)-.5));
	vec3 c=vec3(.021,.028,.064)+vec3(.066,.121,.188)*spec;
	c+=vec3(.213,.22,.316)*lane_light*step(.61,fract(world.z/10.));
	c+=vec3(.521,.391,.172)*(1.-smoothstep(.137,.211,abs(x)));
	c+=vec3(.196,.118,.089)*exp(-abs(lane-3.)*3.)*wet;
	c+=vec3(.061,.07,.155)*exp(-abs(lane-1.6)*.41)*n;
	float headlight=pow(abs(sin((x+ripple)*3.42+world.z*.035)),3.)*wet;
	float strip=pow(abs(sin((x+ripple)*5.809)),9.)*wet;
	vec3 lamp=mix(vec3(.227,.266,.593),vec3(.433,.047,.039),step(0.,x));
	c+=lamp*(headlight*.485+strip*.541)*(.746+.254*sin(world.z*.217+clock*3.171));
	float haze=smoothstep(42.,450.,length(VERTEX));
	ALBEDO=mix(c,vec3(.047,.075,.153),haze);
}
