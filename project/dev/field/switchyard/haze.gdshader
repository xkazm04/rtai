shader_type canvas_item;
render_mode unshaded;

// A cool interval inside the mill, bracketed by the two sides of the blast.
uniform sampler2D foundry : source_color, filter_linear;
uniform float course;
uniform float clock;

void fragment() {
	float inside = smoothstep(.16,.27,course) * (1.-smoothstep(.72,.88,course));
	vec3 col = texture(TEXTURE,UV).rgb;
	if (inside > 0.) {
		vec2 factory = vec2(UV.x + .044*(course-.5), UV.y);
		col = mix(col,texture(foundry,factory).rgb,inside);
	}
	float pulse = sin(27.*UV.x + clock*4.63) * cos(29.*UV.y-clock*6.37);
	float hot = smoothstep(.24,.76,col.r-col.b);
	col.rgb *= 1. + hot*(.16*pulse+.064*sin(clock*8.6));
	float mid = smoothstep(.21,.56,UV.y)*(1.-smoothstep(.6,.81,UV.y));
	col = mix(col,vec3(.044,.094,.102),mid*(.28+inside*.16));
	float sides = smoothstep(.24,.68,length(SCREEN_UV-.5));
	col *= 1.-sides*.24;
	COLOR = vec4(col,1.);
}
