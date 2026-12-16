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
	float wrap = .324 - 4.*x;
	float layer = cos(x*TAU) - .955;
	float u = fract(wrap + .137*layer);
	float v = .596 - asin(clamp(EYEDIR.y,-1.,1.))*1.09;
	float branch = clamp(layer,-1.,0.);
	float seam = min(u,1.-u);
	vec3 plate = texture(town, vec2(u,v+.041*branch)).rgb;
	float paper = smoothstep(.04, .68, dot(plate, vec3(.38,.47,.15)));
	float horizon = smoothstep(.23,.65,v);
	vec3 cloud = mix(vec3(.02029, .41254, .48515), vec3(1., .92158, .67244), smoothstep(.021,.419,v));
	cloud = mix(cloud, vec3(1., .37124, .21586), horizon*.68);
	vec2 ray = vec2((x+.086)*TAU, EYEDIR.y-.205);
	float radius = length(ray);
	float beam = fract(atan(ray.x,ray.y)*24./TAU);
	float stripe = smoothstep(.39,.41,beam)*(1.-smoothstep(.68,.69,beam));
	cloud = mix(cloud, vec3(1., .86316, .55201), .51*stripe*(1.-smoothstep(.1,.77,radius)));
	vec2 dots = fract(mat2(vec2(.8,.6),vec2(-.6,.8))*(SCREEN_UV*vec2(268.,167.)))-.5;
	float dot_ink = 1.-smoothstep(.17,.34,length(dots));
	cloud = mix(cloud, vec3(.56471, .08228, .11954), dot_ink*.31*(1.-smoothstep(.129,.182,radius)));
	cloud = mix(cloud, vec3(1., .86316, .40724), 1.-smoothstep(.121,.122,radius));
	cloud = mix(cloud, mix(vec3(1., .81485, .15593), vec3(1., .10702, .0648), (1.-smoothstep(.236,.437,v))), 1.-smoothstep(.114,.115,radius));
	vec3 city = mix(vec3(.02624, .11954, .1912), vec3(.53948, .3467, .36131), smoothstep(.19,.664,v));
	city = mix(city, vec3(1., .68669, .41789), smoothstep(.43,.81,v)*.41);
	paper = mix(1.,paper,smoothstep(.002,.047,seam));
	vec3 skyline = mix(city, cloud, paper);
	float shaft = tower(vec2(u>.5 ? u-1. : u,v+.07*branch));
	COLOR = mix(skyline,mix(city,vec3(.0185, .06125, .13843),.19),shaft);
}
