extends RefCounted

const FRAME := preload("res://assets/art/pixel/ui_frame.png")
const BUTTON := preload("res://assets/art/pixel/ui_button.png")
const BUTTON_PRESSED := preload("res://assets/art/pixel/ui_button_pressed.png")


static func build() -> Theme:
	var theme := Theme.new()
	theme.set_stylebox("panel", "Panel", _style(FRAME, 7))
	theme.set_stylebox("normal", "Button", _style(BUTTON, 8))
	theme.set_stylebox("hover", "Button", _style(BUTTON, 8, Color("#fff2c4")))
	theme.set_stylebox("pressed", "Button", _style(BUTTON_PRESSED, 8))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme.set_color("font_color", "Button", Color("#fff1c7"))
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", Color("#fff1c7"))
	theme.set_constant("outline_size", "Label", 1)
	theme.set_color("font_outline_color", "Label", Color("#33243a"))
	return theme


static func panel_style() -> StyleBoxTexture:
	return _style(FRAME, 7)


static func button_style(pressed := false) -> StyleBoxTexture:
	return _style(BUTTON_PRESSED if pressed else BUTTON, 8)


static func _style(texture: Texture2D, content_margin: float, tint := Color.WHITE) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.texture_margin_left = 4.0
	style.texture_margin_right = 4.0
	style.texture_margin_top = 4.0
	style.texture_margin_bottom = 4.0
	style.content_margin_left = content_margin
	style.content_margin_right = content_margin
	style.content_margin_top = content_margin
	style.content_margin_bottom = content_margin
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	style.modulate_color = tint
	return style
