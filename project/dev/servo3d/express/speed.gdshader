shader_type canvas_item;
render_mode unshaded;
uniform float surge = 0.0;
uniform float sweep = 0.0;

// A few short tapered marks in the corners during the dive and boost.
// Reserve the middle of the frame for the parcel, the timing cue and the fighter.
float wedge(float angle, float radius, float count) {
	float n = floor(angle*count);
	float t = fract(angle*count);
	float level = fract(sin(n*43.277)*2478.651);
	float phase = fract(sweep + n*.143) * .32;
	float start = .84 - level*.305 + phase;
	float width = max(radius-start,0.) * (level*.32 + .035);
	float brush = 1.-smoothstep(width,width+.032,abs(t-.5));
	return brush*smoothstep(start,start+.04,radius) * (1.-smoothstep(.26,.32,phase));
}

void fragment() {
	vec2 ray = (UV-.5)*2.;
	float angle = atan(ray.y,ray.x)/TAU;
	float r = length(ray);
	float weight = wedge(angle,r,149.)*.62 + wedge(angle+.24,r,62.);
	COLOR = vec4(.96,.977,1.,surge * weight * smoothstep(.63,1.35,r));
}
