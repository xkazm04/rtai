shader_type canvas_item;
// n34 recoil R1: the drawn gun recoil on Rivet's card (RivetRecoilDraw). The arm and the weapon
// (a capsule from the shoulder `pivot` to the cell's measured `muzzle`) turn about the shoulder by
// `theta` and fold back along the barrel by `fold` texels, weighted from 0 at the shoulder to 1 at
// the gun, so the arm bends and the body stays. All in texels of the current cell (unmirrored).
// Drawn by inverse sampling: a texel takes the colour of the point the warp carried onto it.

uniform vec4 cell_px = vec4(0.0);    // the cell's rect in the texture (x, y, w, h), texels
uniform vec2 tex_px = vec2(1.0);     // the texture's size, texels
uniform vec2 pivot = vec2(0.0);      // the shoulder, cell texels
uniform vec2 muzzle = vec2(1.0, 0.0); // the gun's measured muzzle, cell texels
uniform float theta = 0.0;           // radians, + = clockwise on screen
uniform float fold = 0.0;            // texels back along the barrel
uniform float radius = 30.0;         // the arm/gun capsule's half width, texels
uniform vec4 feet = vec4(-1000.0);   // the boot line's two ends (xy, zw), cell texels: held still
uniform float foot_guard = 20.0;     // no warp within this of a boot, texels (eased from 0.4 of it)


varying vec4 tint;


void vertex() {
	tint = COLOR;  // the fragment's COLOR already carries the texture: keep the modulate alone
}


float weight(vec2 q) {
	vec2 d = muzzle - pivot;
	float len2 = max(dot(d, d), 1.0);
	float t = dot(q - pivot, d) / len2;
	float off = length(q - (pivot + d * clamp(t, 0.0, 1.6)));
	float foot = min(length(q - feet.xy), length(q - feet.zw));
	float planted = smoothstep(foot_guard * 0.4, foot_guard, foot);
	return smoothstep(0.2, 0.7, t) * (1.0 - smoothstep(radius * 0.6, radius, off)) * planted;
}


vec2 moved(vec2 q) {
	vec2 r = q - pivot;
	float c = cos(theta);
	float s = sin(theta);
	vec2 turned = vec2(r.x * c - r.y * s, r.x * s + r.y * c) + pivot;
	vec2 back = -normalize(muzzle - pivot + vec2(0.0001)) * fold;
	return (turned - q + back) * weight(q);
}


void fragment() {
	vec2 p = UV * tex_px - cell_px.xy;
	vec2 q = p;
	for (int i = 0; i < 4; i++) {
		q = p - moved(q);
	}
	if (q.x < 0.0 || q.y < 0.0 || q.x > cell_px.z || q.y > cell_px.w) {
		COLOR = vec4(0.0);
	} else {
		COLOR = texture(TEXTURE, (cell_px.xy + q) / tex_px) * tint;
	}
}
