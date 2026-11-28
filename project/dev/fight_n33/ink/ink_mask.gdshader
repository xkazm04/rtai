// Green identifies the card's alpha-cut silhouette in the actual scene and pose.
shader_type canvas_item;

void fragment() {
	COLOR = COLOR.a >= 0.45 ? vec4(0.0, 1.0, 0.0, 1.0) : vec4(0.106, 0.082, 0.090, 1.0);
}
