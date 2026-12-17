extends Node3D
## A curved gallery encloses the live pontoon decks. Mipmapped artwork stays
## on the far wall. The arch turns back into the roof above a low angle lens.

var _clock := ShaderMaterial.new()


func build(_paint: Material) -> void:
	var vault := CylinderMesh.new()
	vault.top_radius = 44.
	vault.bottom_radius = 44.
	vault.height = 34.24
	vault.radial_segments = 120
	vault.cap_top = false
	vault.cap_bottom = false
	_clock.shader = preload("res://dev/field/shift/vault.gdshader")
	var wall := ShiftKit01.mount(self, vault, _clock, Vector3(-6, 16.28, -8))
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func sync(tick: int) -> void:
	_clock.set_shader_parameter(&"beat", tick / 60.)


func surface(vault: Texture2D) -> void:
	_clock.set_shader_parameter(&"pane", vault)
