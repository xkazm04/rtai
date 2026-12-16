shader_type canvas_item;
render_mode unshaded;
uniform float echo;
uniform float time;
uniform float alarm;
uniform sampler2D frame : hint_screen_texture, filter_nearest, repeat_disable;

// The scan stays at a fixed multiple of display pixels to avoid slow interference bands.
void fragment() {
	vec2 pixels = 1./SCREEN_PIXEL_SIZE;
	float pitch = clamp(round(pixels.y/450.),1.,6.);
	vec2 cell = floor(SCREEN_UV*pixels/pitch);
	vec2 uv = (cell+.5)*pitch*SCREEN_PIXEL_SIZE;
	// Receiver disturbance only at the rim, under the HUD and clear of combat.
	vec2 edge = 2.*SCREEN_UV-1.;
	float fade = smoothstep(.49,1.,abs(edge.x));
	float sweep = fract(uv.y+.93*time);
	float tear = step(.87,sweep) + step(.94,fract(sweep*2.7));
	float spill = echo*fade*tear;
	uv.x += pitch*SCREEN_PIXEL_SIZE.x * round(4.*spill*sin(floor(cell.y*.12)));
	vec3 srgb = textureLod(frame,uv,0.).rgb;
	if (spill > 0.) {
		vec2 shift = vec2(pitch*SCREEN_PIXEL_SIZE.x*round(5.*spill),0.);
		srgb.r = textureLod(frame,uv+shift,0.).r;
		srgb.g = textureLod(frame,uv-shift,0.).g;
	}
	// The phase change cools the phosphors while sparing the amber warning lights.
	float cold = smoothstep(.025,.19,srgb.g-srgb.r);
	srgb *= mix(vec3(1.),vec3(.69,.86,1.25),alarm*cold);
	vec2 bit = mod(cell,2.);
	float threshold = dot(bit,vec2(.5,.75))-bit.x*bit.y-.375;
	float mask = cos(SCREEN_UV.y*pixels.y*3.14159265/pitch);
	vec3 c = floor(31.*srgb + .5 + threshold*.61)/31.;
	float dark = dot(edge,edge)*.068;
	COLOR = vec4(c*(1.027-.068*mask-dark),1.);
}
