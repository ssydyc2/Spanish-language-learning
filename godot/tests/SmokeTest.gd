extends SceneTree

var failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	get_root().size = Vector2i(844, 390)
	var packed_main: PackedScene = load("res://scenes/Main.tscn")
	if packed_main == null:
		_fail("Main.tscn could not be loaded")
		quit(1)
		return

	var main := packed_main.instantiate()
	get_root().add_child(main)
	await process_frame
	await physics_frame
	await process_frame

	_check(main.get("active_mode") == "2d", "Game uses one all-2D runtime")
	_check(main.get("current_scene_id") == "village", "Game starts in the village")
	var world_viewport: SubViewport = main.get("world_viewport")
	var world_display: TextureRect = main.get("world_display")
	_check(world_viewport != null and world_viewport.size == Vector2i(844, 390), "World renders at the final 844x390 mobile resolution")
	_check(world_viewport.snap_2d_transforms_to_pixel and world_viewport.snap_2d_vertices_to_pixel, "World snaps 2D transforms and vertices to pixels")
	_check(world_viewport.msaa_3d == Viewport.MSAA_DISABLED and not world_viewport.use_taa, "Pixel world has no smoothing AA")
	_check(world_display != null and world_display.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "World display uses nearest filtering")
	_check(world_display != null and world_display.material == null, "Palette is not changed by a post-processing material")
	_check(main.find_child("World3D", true, false) == null, "No 3D world is instantiated")
	_check(main.get("world_2d").get_parent() == world_viewport, "World2D lives inside the fixed SubViewport")
	_check(main.get_node("SharedHUD").get_parent() == main, "High-resolution HUD stays outside the world SubViewport")
	var pixel_theme: Theme = main.get("pixel_ui_theme")
	_check(pixel_theme.get_stylebox("panel", "Panel") is StyleBoxTexture, "HUD panels use a nine-slice pixel texture")
	_check(main.find_child("PixelJoystick", true, false) != null, "Mobile joystick remains available")

	var village: Node2D = main.get("current_location_2d")
	_check(village != null and village.scene_id == "village", "Village is a MapLocation scene")
	_check(village.get_world_size() == Vector2(1824, 862), "Village is larger than the camera viewport for exploration")
	_check(village.get_street_count() == 3, "Village exposes three connected street areas")
	_check(village.get_connector_count() == 3, "Village keeps three expansion lanes")
	_check(village.get_portals().size() == 3, "Village keeps three entry portals")
	_check(village.get_spawn_position("Start").is_equal_approx(Vector2(916, 492)), "Start spawn is in the large central plaza")
	_check(village.get_spawn_position("SchoolReturn").is_equal_approx(Vector2(528, 306)), "School return is outside the cream building")
	_check(village.get_spawn_position("LibraryReturn").is_equal_approx(Vector2(1072, 286)), "Library return is outside the turquoise building")
	_check(village.get_spawn_position("CafeReturn").is_equal_approx(Vector2(1405, 405)), "Cafe return is outside the complete coral building")
	_check(village.is_position_walkable(Vector2(916, 492)), "Main plaza is walkable")
	_check(village.is_position_walkable(Vector2(528, 267)), "School entrance is walkable")
	_check(village.is_position_walkable(Vector2(1072, 238)), "Library entrance is walkable")
	_check(village.is_position_walkable(Vector2(1405, 357)), "Cafe entrance is walkable")
	_check(village.is_position_walkable(Vector2(1100, 700)), "Lower expansion lane is walkable")
	_check(not village.is_position_walkable(Vector2(200, 100)), "Building roof area is not walkable")
	_check_reference_background(village, "ReferenceMatchedVillage", "village", Vector2(1824, 862))
	var portal_ids := []
	for portal in village.get_portals():
		portal_ids.append(portal.portal_id)
	_check(portal_ids.has("school-door") and portal_ids.has("library-door") and portal_ids.has("cafe-door"), "Public village portal IDs are unchanged")

	var player: CharacterBody2D = main.get("player_2d")
	var player_sprite: AnimatedSprite2D = main.get("player_sprite_2d")
	_check(player != null and player.global_position.distance_to(Vector2(916, 492)) < 0.1, "Player starts in the large central plaza")
	var camera: Camera2D = main.get("camera_2d")
	main.call("_update_camera_2d", true)
	_check(camera.global_position.is_equal_approx(player.global_position.round()), "Village camera keeps the player centered away from map edges")
	var player_collision: CollisionShape2D = player.get_child(2) as CollisionShape2D
	_check(player_collision != null and player_collision.shape is CircleShape2D and is_equal_approx(player_collision.shape.radius, 7.0), "Player uses a small foot collision")
	_check(player_sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Player uses nearest filtering")
	for direction in ["side", "down", "up"]:
		_check(player_sprite.sprite_frames.has_animation("walk_" + direction), "%s walk animation exists" % direction)
		_check(player_sprite.sprite_frames.get_frame_count("walk_" + direction) == 4, "%s walk uses four frames" % direction)
		_check(is_equal_approx(player_sprite.sprite_frames.get_animation_speed("walk_" + direction), 8.0), "%s walk runs at 8 fps" % direction)
		_check(player_sprite.sprite_frames.get_frame_count("idle_" + direction) == 2, "%s idle uses two frames" % direction)
	var first_frame := player_sprite.sprite_frames.get_frame_texture("walk_side", 0)
	_check(first_frame.get_width() == 56 and first_frame.get_height() == 72, "Player frames preserve the generated chibi detail at 56x72")
	main.call("_update_player_visual_2d")
	_check(player_sprite.position == Vector2(0, -36) and player_sprite.scale == Vector2.ONE, "Player stays on integer coordinates without runtime scaling")

	var animals: Array = village.get_characters()
	_check(animals.size() == 3, "Cat, dog, and alpaca are separate interactive characters")
	var animal_ids := []
	for animal in animals:
		animal_ids.append(animal.character_id)
		var animal_sprite: AnimatedSprite2D = animal.get_node("Sprite")
		_check(animal_sprite.sprite_frames.get_frame_count("idle") == 2, "%s has a two-frame idle" % animal.character_id)
		_check(animal_sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "%s uses nearest filtering" % animal.character_id)
		player.global_position = animal.global_position
		await physics_frame
		await physics_frame
		main.call("_update_interaction_2d", true)
		_check(main.get("active_character_2d") == animal, "%s can be approached" % animal.character_id)
		main.call("_use_primary_action")
		_check(main.get("practice_prompt_panel").visible and main.get("practice_prompt_mode") == "animal_dialogue", "%s opens a dialogue" % animal.character_id)
		main.get("practice_prompt_panel").visible = false
	_check(animal_ids.has("cat") and animal_ids.has("dog") and animal_ids.has("alpaca"), "All three requested animal IDs are present")

	var expected_characters := {"school": 1, "cafe": 0, "library": 1}
	var expected_returns := {"school": "SchoolReturn", "cafe": "CafeReturn", "library": "LibraryReturn"}
	for scene_id in ["school", "cafe", "library"]:
		main.call("_load_location", scene_id, "Entry")
		await process_frame
		await physics_frame
		var location: Node2D = main.get("current_location_2d")
		_check(main.get("active_mode") == "2d" and main.get("current_scene_id") == scene_id, "%s uses the shared 2D runtime" % scene_id)
		_check(location.get_world_size() == Vector2(844, 390), "%s uses the full reference-matched canvas" % scene_id)
		_check(location.get_characters().size() == expected_characters[scene_id], "%s has the expected NPC count" % scene_id)
		_check(location.get_portals().size() == 1, "%s has one exit portal" % scene_id)
		_check_reference_background(location, "ReferenceMatchedInterior", scene_id)
		var exit_portal: Area2D = location.get_portals()[0]
		_check(exit_portal.destination_scene == "village" and exit_portal.destination_spawn == expected_returns[scene_id], "%s exit keeps its return spawn" % scene_id)
		if not location.get_characters().is_empty():
			var npc: Area2D = location.get_characters()[0]
			var npc_sprite: AnimatedSprite2D = npc.get_node("Sprite")
			_check(npc_sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "%s NPC uses nearest filtering" % scene_id)
			_check(npc_sprite.sprite_frames.get_frame_count("idle") == 2, "%s NPC has a two-frame idle" % scene_id)
			player.global_position = npc.global_position
			await physics_frame
			await physics_frame
			main.call("_update_interaction_2d", true)
			_check(main.get("active_character_2d") == npc, "%s NPC interaction area detects the player" % scene_id)
			main.call("_use_primary_action")
			var prompt: Control = main.get("practice_prompt_panel")
			_check(prompt.visible, "%s NPC still opens the learning prompt" % scene_id)
			if scene_id == "school":
				_check(main.get("practice_prompt_mode") == "teacher_intro", "Teacher still opens course study")
			else:
				_check(main.get("practice_prompt_mode") == "practice", "Scholar still opens vocabulary practice")
			prompt.visible = false

	if failures.is_empty():
		print("Reference-matched all-2D village smoke test passed")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_reference_background(location: Node2D, node_name: String, label: String, expected_size := Vector2(844, 390)) -> void:
	var sprite: Sprite2D = location.get_node_or_null(node_name)
	_check(sprite != null, "%s has its reference-matched production background" % label)
	if sprite == null:
		return
	_check(sprite.texture != null and sprite.texture.get_size() == expected_size, "%s background has the expected authored size" % label)
	_check(sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "%s background uses nearest filtering" % label)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_fail(label)


func _fail(label: String) -> void:
	failures.append("FAIL: " + label)
