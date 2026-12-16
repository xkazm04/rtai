shader_type sky;
uniform sampler2D town : source_color, filter_linear, repeat_disable;

// A stepped mill and its lit slots cover the join at the edge of each skyline plate.
float tower(vec2 p) {
	float x = abs(p.x);
	float y = p.y;
	float width = .009 + .012*step(.22,y) + .019*step(.29,y);
	width += .021*step(.45,y) + .017*step(.62,y);
	float trim = step(abs(y-.308),.006) + step(abs(y-.471),.009);
	float wall = 1.-smoothstep(width+.005*trim,width+.005*trim+.001,x);
	float windows = smoothstep(.18,.26,fract(p.x*98.+.41));
	windows *= 1.-smoothstep(.59,.71,fract(p.x*98.+.41));
	windows *= step(.34,y)*(1.-step(.508,y))*(1.-trim)*step(x,.034);
	return wall*step(.169,y)*(1.-.84*windows);
}

void sky() {
	float x = atan(EYEDIR.x, -EYEDIR.z) / TAU;
	float wrap =  .17 - 6.*x;
	float layer = cos(x*TAU) - .955;
	float u = fract(wrap + .137*layer);
	float v = .642 - asin(clamp(EYEDIR.y,-1.,1.))*2.52;
	float branch = clamp(layer,-1.,0.);
	float seam = min(u,1.-u);
	vec3 plate = texture(town, vec2(u,v+.041*branch)).rgb;
	float paper = smoothstep(.04,.68,dot(plate,vec3(.38,.47,.15)));
	paper = mix(1.,paper,smoothstep(.002,.068,v+.041*branch));
	vec3 cloud = mix(vec3(.8388, .56471, .30947),vec3(1., .7991, .56471),smoothstep(.03,.38,v));
	vec3 city = mix(vec3(.08438, .04667, .02624), vec3(.30947, .15593, .07619), smoothstep(.03,.71,v));
	city = mix(city, vec3(1., .73791, .43966), smoothstep(.22,.74,v)*.79);
	paper = mix(1.,paper,smoothstep(.002,.047,seam));
	vec3 skyline = mix(city,cloud,paper);
	vec2 uv = SCREEN_UV;
	vec2 spot = floor(uv*vec2(880.,510.));
	vec3 grain = fract(vec3(spot.xyx)*vec3(.1031,.103,.0973));
	grain += dot(grain,grain.yzx+33.33);
	float fleck = fract((grain.x+grain.y)*grain.z);
	float cut = sin(dot(uv,vec2(764.,1053.))+4.*sin(uv.x*33.)+2.8*sin(uv.y*82.) + 1.41*fleck);
	float scratch = smoothstep(.28,.84,cut);
	float cloud_band = .083*sin(uv.x*16.)+.075*cos(uv.x*12.+uv.y*5.);
	float shadow = 1.-smoothstep(-.046,.309,uv.y + cloud_band);
	skyline = mix(skyline,vec3(.03955, .02217, .01229),scratch*shadow*(.37+.73*fleck));
	float shaft = tower(vec2(u>.5 ? u-1. : u,v+.07*branch));
	COLOR = mix(skyline,mix(city,vec3(.04231, .02029, .01229),.41),shaft);
}
