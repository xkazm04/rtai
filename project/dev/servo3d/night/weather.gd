extends RefCounted
## Blue-hour atmosphere and response of the rain-slick materials.


static func sky() -> Environment:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = preload("res://dev/servo3d/night/sky.gdshader")
	mat.set_shader_parameter(&"clouds", preload("res://dev/servo3d/night/sky.png"))
	var env: Environment = Environment.new()
	env.sky = Sky.new()
	env.sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9ab7e4")
	env.ambient_light_energy = .30
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = .81
	env.tonemap_white = 4.
	env.fog_enabled = true
	env.fog_density = .013
	env.fog_light_color = Color("354c70")
	env.fog_light_energy = .67
	env.fog_sky_affect = .09
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = .0049
	env.volumetric_fog_length = 43
	env.volumetric_fog_sky_affect = .12
	env.volumetric_fog_ambient_inject = .14
	env.glow_enabled = true
	env.glow_intensity = 1.04
	env.glow_strength = .99
	env.glow_hdr_threshold = .99
	env.glow_hdr_scale = 1.6
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.ssao_enabled = true
	env.ssao_radius = .76
	env.ssao_intensity = 2.22
	env.ssr_enabled = true
	return env
