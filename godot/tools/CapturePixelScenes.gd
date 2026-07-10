extends SceneTree

const CAPTURES := [
	["village_center", "village", "Start"],
	["village_school", "village", "SchoolReturn"],
	["village_library", "village", "LibraryReturn"],
	["village_cafe", "village", "CafeReturn"],
	["school", "school", "Entry"],
	["cafe", "cafe", "Entry"],
	["library", "library", "Entry"]
]


func _init() -> void:
	call_deferred("_capture")


func _capture() -> void:
	get_root().size = Vector2i(844, 390)
	var packed: PackedScene = load("res://scenes/Main.tscn")
	var main := packed.instantiate()
	get_root().add_child(main)
	await process_frame
	await process_frame
	var output_dir := OS.get_environment("PIXEL_CAPTURE_DIR")
	if output_dir.is_empty():
		output_dir = ProjectSettings.globalize_path("user://pixel-captures")
	DirAccess.make_dir_recursive_absolute(output_dir)
	for capture in CAPTURES:
		var capture_name: String = capture[0]
		var scene_id: String = capture[1]
		var spawn_name: String = capture[2]
		main.call("_load_location", scene_id, spawn_name)
		for frame_index in range(8):
			await process_frame
		RenderingServer.force_draw(false)
		await process_frame
		var image := get_root().get_texture().get_image()
		var path := "%s/%s.png" % [output_dir, capture_name]
		var error := image.save_png(path)
		if error != OK:
			push_error("Capture failed for %s: %s" % [capture_name, error_string(error)])
		else:
			print("Captured %s" % path)
	quit()
