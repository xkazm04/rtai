shader_type canvas_item;
// GauntletPropFront (n45 stall-roof): the street as it is printed, copied before any body was drawn
// (city_occlusion.gdshader's way), laid over a body at the strength of the vertex colour. Where
// nobody is hidden it lands on itself and changes no pixel.

uniform sampler2D world_tex : hint_screen_texture, filter_nearest;

void fragment() {
	COLOR = vec4(texture(world_tex, SCREEN_UV).rgb, COLOR.a);
}
