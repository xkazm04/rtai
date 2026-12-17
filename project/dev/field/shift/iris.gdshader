shader_type canvas_item;
render_mode unshaded;

// A feathered falloff lives below the interface. Warm at the footlights,
// cooler at the top gallery, and transparent across the action.
void fragment() {
	vec2 p = (UV-.5)*vec2(1.727,1.597);
	float edge = smoothstep(.49,1.227,length(p));
	vec3 hue = mix(vec3(.087,.043,.115),vec3(.143,.043,.057),UV.y);
	COLOR = vec4(hue,edge*.247);
}
