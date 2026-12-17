shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
varying vec3 local;
instance uniform bool airship = false;
instance uniform float finish = 0.;

void vertex() {
	local = VERTEX;
}

vec3 silk(vec3 p) {
	vec2 poster = p.xy*vec2(3.08,1.14);
	vec3 icon = texture(face,poster*vec2(.5,-.5)+.5).rgb;
	float angle = atan(p.y,p.z);
	float rib = max(smoothstep(.957,.993,cos(angle*13.)),smoothstep(.982,.996,cos(p.x*42.)));
	vec3 canvas = mix(vec3(.563,.017,.043),vec3(.923,.189,.041),.5-.5*p.y);
	canvas *= 1.-rib*.814;
	float stamp = 1.-smoothstep(.907,.948,length(poster));
	return mix(canvas,icon,stamp);
}

void fragment() {
	vec2 uv = vec2(.5,.5)+local.xy*vec2(.486,-.486);
	vec3 skin = texture(face,uv).rgb;
	float facing = max(.0,dot(NORMAL,VIEW));
	float gold = smoothstep(.067,.297,skin.g);
	vec3 foil = vec3(.947,.231,.009);
	if(airship) {
		skin = silk(local);
	} else {
		vec3 moon = mix(skin*vec3(.31,.691,2.1),skin.bgr*vec3(.563,1.303,.891),gold);
		skin = mix(skin,moon,finish);
		foil = mix(foil,vec3(.031,.431,.917),finish);
	}
	float front = airship?1.:smoothstep(-.216,.201,local.z);
	vec3 hue = mix(foil,skin,front);
	float depth = clamp(local.z*.71+.31,.34,1.);
	float flash = smoothstep(.57,.991,1.-facing)*smoothstep(.01,.371,hue.r+hue.g);
	vec3 rim = mix(vec3(1.,.232,.026),vec3(.101,.657,1.),finish);
	ALBEDO = hue*.836;
	ROUGHNESS = airship?.632:.334+gold*.137;
	METALLIC = airship?.086:.427;
	EMISSION = hue*(.381+.143*depth)+rim*flash*.482;
}
