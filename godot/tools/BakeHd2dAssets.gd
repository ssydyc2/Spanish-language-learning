extends SceneTree

const VillageArtScript := preload("res://scripts/AndeanVillageArt.gd")
const PropAtlasScript := preload("res://scripts/AndeanPropAtlasArt.gd")
const OUTPUT_DIRECTORY := "res://assets/art/village"
const LAYER_OUTPUTS := [
	[VillageArtScript.ArtLayer.BACKDROP, "andean_backdrop.png"],
	[VillageArtScript.ArtLayer.UPPER_STREET, "andean_upper_street.png"],
	[VillageArtScript.ArtLayer.LOWER_STREET, "andean_lower_street.png"],
	[VillageArtScript.ArtLayer.FOREGROUND, "andean_foreground.png"]
]
const CHARACTER_SHEETS := [
	["res://assets/art/player_run_spritesheet.png", "student_walk_side.png"],
	["res://assets/art/player_run_front_spritesheet.png", "student_walk_front.png"],
	["res://assets/art/player_run_back_spritesheet.png", "student_walk_back.png"]
]


func _init() -> void:
	call_deferred("_bake")


func _bake() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIRECTORY))
	for layer_data in LAYER_OUTPUTS:
		await _bake_art_layer(layer_data[0], layer_data[1])
	await _bake_composite_reference()
	await _bake_prop_atlas()
	for sheet_data in CHARACTER_SHEETS:
		_bake_character_sheet(sheet_data[0], sheet_data[1])
	print("HD-2D raster assets baked into %s" % OUTPUT_DIRECTORY)
	quit()


func _bake_art_layer(layer_value: int, file_name: String) -> void:
	var viewport := _new_bake_viewport(Vector2i(1200, 360), true)
	var art := Node2D.new()
	art.set_script(VillageArtScript)
	art.set("art_layer", layer_value)
	viewport.add_child(art)
	await _save_viewport(viewport, file_name)


func _bake_composite_reference() -> void:
	var viewport := _new_bake_viewport(Vector2i(1200, 360), false)
	for layer_data in LAYER_OUTPUTS:
		var art := Node2D.new()
		art.set_script(VillageArtScript)
		art.set("art_layer", layer_data[0])
		viewport.add_child(art)
	await _save_viewport(viewport, "andean_concept.png")


func _bake_prop_atlas() -> void:
	var viewport := _new_bake_viewport(Vector2i(256, 96), true)
	var art := Node2D.new()
	art.set_script(PropAtlasScript)
	viewport.add_child(art)
	await _save_viewport(viewport, "andean_props.png")


func _new_bake_viewport(size_value: Vector2i, transparent: bool) -> SubViewport:
	var viewport := SubViewport.new()
	viewport.size = size_value
	viewport.transparent_bg = transparent
	viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.snap_2d_transforms_to_pixel = true
	viewport.snap_2d_vertices_to_pixel = true
	get_root().add_child(viewport)
	return viewport


func _save_viewport(viewport: SubViewport, file_name: String) -> void:
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	var image := viewport.get_texture().get_image()
	var error := image.save_png("%s/%s" % [OUTPUT_DIRECTORY, file_name])
	if error != OK:
		push_error("Failed to save %s: %s" % [file_name, error_string(error)])
	viewport.queue_free()
	await process_frame


func _bake_character_sheet(source_path: String, file_name: String) -> void:
	var source_texture: Texture2D = load(source_path)
	var source := source_texture.get_image()
	var source_frame_width := source.get_width() / 6
	var output := Image.create_empty(48 * 6, 64, false, Image.FORMAT_RGBA8)
	for frame_index in range(6):
		var frame := Image.create_empty(source_frame_width, source.get_height(), false, source.get_format())
		frame.blit_rect(source, Rect2i(source_frame_width * frame_index, 0, source_frame_width, source.get_height()), Vector2i.ZERO)
		frame.resize(48, 64, Image.INTERPOLATE_NEAREST)
		_quantize_character_frame(frame)
		output.blit_rect(frame, Rect2i(0, 0, 48, 64), Vector2i(frame_index * 48, 0))
	var error := output.save_png("%s/%s" % [OUTPUT_DIRECTORY, file_name])
	if error != OK:
		push_error("Failed to save %s: %s" % [file_name, error_string(error)])


func _quantize_character_frame(image: Image) -> void:
	var levels := 7.0
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var color := image.get_pixel(x, y)
			if color.a < 0.38:
				image.set_pixel(x, y, Color.TRANSPARENT)
				continue
			image.set_pixel(x, y, Color(
				round(color.r * levels) / levels,
				round(color.g * levels) / levels,
				round(color.b * levels) / levels,
				1.0
			))
