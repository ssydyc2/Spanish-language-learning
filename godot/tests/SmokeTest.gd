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

	_check(main.get("active_mode") == "3d", "Game starts in the true 3D village")
	_check(main.get("current_scene_id") == "village", "Village scene id is preserved")
	var world_viewport: SubViewport = main.get("world_viewport")
	var world_display: TextureRect = main.get("world_display")
	_check(world_viewport != null and world_viewport.size == Vector2i(844, 390), "World renders at the native 844×390 output resolution")
	_check(world_viewport.msaa_3d == Viewport.MSAA_2X and not world_viewport.use_taa, "World uses lightweight spatial MSAA without temporally blurred TAA")
	_check(world_display != null and world_display.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "World display uses nearest-neighbor filtering")
	_check(world_display != null and world_display.material is ShaderMaterial, "Stable warm-light/cool-shadow HD-2D color grade remains active")
	_check(main.get("world_3d").get_parent() == world_viewport, "World3D lives inside the fixed SubViewport")
	_check(main.get_node("SharedHUD").get_parent() == main, "HUD remains outside the world SubViewport")

	var village: Node3D = main.get("village")
	if village == null:
		_fail("3D village was not instantiated")
	else:
		_check(village.get_street_count() == 2, "Village exposes two real 3D streets")
		_check(village.get_connector_count() == 2, "Village exposes two stair connectors")
		_check(village.get_street_elevations() == Vector2(0, 2.2), "Street elevations are 0m and 2.2m")
		_check(village.get_portals().size() == 3, "Village exposes exactly three portals")
		_check(village.get_spawn_position("Start").is_equal_approx(Vector3(0, 0.12, 5.2)), "Start spawn is on the lower street")
		_check(village.get_spawn_position("SchoolReturn").is_equal_approx(Vector3(0, 2.32, -5.25)), "School return is on the upper street")
		_check(village.get_spawn_position("LibraryReturn").is_equal_approx(Vector3(-10, 0.12, 2.25)), "Library return is on the lower street")
		_check(village.get_spawn_position("CafeReturn").is_equal_approx(Vector3(10, 0.12, 2.25)), "Cafe return is on the lower street")
		_check(village.get_node_or_null("BlenderAndeanVillage") != null, "Blender GLB visual model is instantiated")
		var imported_meshes := village.get_node("BlenderAndeanVillage").find_children("*", "MeshInstance3D", true, false)
		_check(imported_meshes.size() >= 20 and imported_meshes.size() <= 30, "Blender scene stays within the 26-batch mobile draw-call budget")
		_check(village.get_node_or_null("WorldCollision/LowerStreetSurface") is StaticBody3D, "Lower street has a collision surface")
		_check(village.get_node_or_null("WorldCollision/UpperStreetSurface") is StaticBody3D, "Upper street has a collision surface")
		_check(village.get_node_or_null("WorldCollision/WestHiddenRamp") is StaticBody3D, "West staircase has a hidden ramp")
		_check(village.get_node_or_null("WorldCollision/EastHiddenRamp") is StaticBody3D, "East staircase has a hidden ramp")
		_check(village.get_node_or_null("WorldCollision/UpperGuardCenter") is StaticBody3D, "Upper street has a fall-prevention guard outside stair openings")
		_check(village.get_node_or_null("GoldenHourEnvironment") is WorldEnvironment, "Golden-hour environment is present")
		_check(village.get_node_or_null("WarmSunFromUpperLeft") is DirectionalLight3D, "Warm directional sun is present")
		_check(village.get_node("WarmSunFromUpperLeft").directional_shadow_mode == DirectionalLight3D.SHADOW_ORTHOGONAL, "World uses stable orthogonal directional shadows")
		_check(is_equal_approx(village.get_node("WarmSunFromUpperLeft").directional_shadow_max_distance, 38.0), "Directional shadow range stays tight for stable high-density sampling")
		var portal_ids := []
		for portal in village.get_portals():
			portal_ids.append(portal.portal_id)
		_check(portal_ids.has("school-door") and portal_ids.has("library-door") and portal_ids.has("cafe-door"), "Portal IDs remain compatible")

	var player_3d: CharacterBody3D = main.get("player_3d")
	var player_sprite: AnimatedSprite3D = main.get("player_sprite_3d")
	_check(player_3d != null and player_3d.global_position.distance_to(Vector3(0, 0.12, 5.2)) < 0.4, "3D player starts on the lower street")
	_check(is_equal_approx(player_3d.floor_snap_length, 0.5), "3D player uses ground snapping")
	_check(is_equal_approx(player_3d.floor_max_angle, deg_to_rad(45.0)), "3D player enforces a 45-degree slope limit")
	_check(player_sprite.sprite_frames.has_animation("walk_side"), "Side walk animation is available in 3D")
	_check(player_sprite.sprite_frames.has_animation("walk_down"), "Front walk animation is available in 3D")
	_check(player_sprite.sprite_frames.has_animation("walk_up"), "Back walk animation is available in 3D")
	_check(player_sprite.sprite_frames.get_frame_count("walk_side") == 6, "3D walking uses six discrete frames")
	_check(is_equal_approx(player_sprite.sprite_frames.get_animation_speed("walk_side"), 7.5), "3D walking animation runs at 7.5 fps")
	var first_frame := player_sprite.sprite_frames.get_frame_texture("walk_side", 0)
	_check(first_frame.get_width() == 48 and first_frame.get_height() == 64, "3D player frames are 48×64")
	main.call("_update_player_visual_3d")
	_check(player_sprite.rotation == Vector3.ZERO and player_sprite.scale == Vector3.ONE, "3D player animation has no squash, rotation, or continuous bounce")
	_check(is_equal_approx(player_sprite.global_position.y - player_3d.global_position.y, 1.29), "Sprite3D feet stay above the lower-street depth surface")
	_check(not player_sprite.shaded, "Pixel player lighting remains stable while billboarded")
	_check(player_sprite.billboard == BaseMaterial3D.BILLBOARD_FIXED_Y, "Sprite3D stays upright so its head cannot lean behind upper-floor facades")
	_check(player_sprite.visible and not player_sprite.no_depth_test, "Depth-tested Sprite3D remains available for correct building occlusion")
	_check(player_sprite.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Depth-tested player does not create a second moving sun shadow")
	_check(is_equal_approx(player_sprite.pixel_size, 17.2 / 390.0), "Sprite3D maps source pixels to native village screen pixels")
	_check(player_sprite.texture_filter == BaseMaterial3D.TEXTURE_FILTER_NEAREST, "Sprite3D keeps nearest-neighbor pixel filtering")
	_check(player_sprite.alpha_cut == SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS, "Sprite3D writes depth before transparent edges")
	_check(main.find_child("HighResolutionPixelStudent", true, false) == null, "Outdoor player no longer uses a screen-space overlay")
	_check(player_3d.get_node_or_null("OccludedPlayerSilhouette") == null, "Outdoor player no longer uses a second through-wall silhouette")

	# Exercise both hidden ramps in both directions instead of only checking node existence.
	for ramp_x in [-4.5, 4.5]:
		player_3d.global_position = Vector3(ramp_x, 0.15, 0.45)
		player_3d.velocity = Vector3.ZERO
		for index in range(4):
			await physics_frame
		Input.action_press("ui_up")
		for index in range(72):
			await physics_frame
		Input.action_release("ui_up")
		_check(player_3d.global_position.y > 1.55 and player_3d.global_position.z < -3.1, "Player can climb connector x=%s (%s)" % [ramp_x, player_3d.global_position])
		Input.action_press("ui_down")
		for index in range(72):
			await physics_frame
		Input.action_release("ui_down")
		_check(player_3d.global_position.y < 0.75 and player_3d.global_position.z > -1.1, "Player can descend connector x=%s" % ramp_x)
	# Attempting to leave the upper street away from a staircase must not drop the player.
	player_3d.global_position = Vector3(0, 2.32, -4.25)
	player_3d.velocity = Vector3.ZERO
	for index in range(4):
		await physics_frame
	Input.action_press("ui_down")
	for index in range(55):
		await physics_frame
	Input.action_release("ui_down")
	_check(player_3d.global_position.y > 1.8 and player_3d.global_position.z < -3.3, "Upper guard prevents direct fall-through outside the stairs (%s)" % player_3d.global_position)
	# The school door and balcony project farther forward than the main wall.
	# The collision front must stop the Sprite3D before those meshes can cut off its head.
	player_3d.global_position = village.get_spawn_position("SchoolReturn")
	player_3d.velocity = Vector3.ZERO
	for index in range(4):
		await physics_frame
	Input.action_press("ui_up")
	for index in range(30):
		await physics_frame
	Input.action_release("ui_up")
	_check(player_3d.global_position.z > -5.55, "School facade blocker stops the player before projecting door and balcony meshes (%s)" % player_3d.global_position)
	player_3d.global_position = village.get_spawn_position("Start")
	player_3d.velocity = Vector3.ZERO

	var camera: Camera3D = village.get("camera")
	_check(camera != null and camera.projection == Camera3D.PROJECTION_ORTHOGONAL, "Village uses an orthographic three-quarter camera")
	_check(camera != null and is_equal_approx(camera.size, 17.2), "Village camera uses the authored framing")
	_check(camera.attributes == null, "Runtime depth of field stays disabled for motion clarity")
	village.update_camera(Vector3(0, 0, 5), true)
	var lower_camera := camera.global_position
	village.update_camera(Vector3(0.8, 0, 5), false)
	_check(camera.global_position.distance_to(lower_camera) < 0.001, "Horizontal camera dead zone prevents constant background shimmer while walking")
	village.update_camera(Vector3(0, 2.2, -5), true)
	var upper_camera := camera.global_position
	_check(upper_camera.y > lower_camera.y and upper_camera.z < lower_camera.z, "Camera interpolates upward and backward between street tiers")
	village.update_camera(player_3d.global_position, true)

	var return_spawns := {
		"school": "SchoolReturn",
		"library": "LibraryReturn",
		"cafe": "CafeReturn"
	}
	for location_id in ["school", "library", "cafe"]:
		main.call("_load_location", location_id, "Entry")
		await process_frame
		_check(main.get("active_mode") == "2d", "%s remains a 2D interior" % location_id)
		_check(main.get("current_scene_id") == location_id, "%s scene id is preserved" % location_id)
		_check(main.get("world_3d").visible == false and main.get("world_2d").visible == true, "%s hides the 3D village" % location_id)

		main.call("_load_location", "village", return_spawns[location_id])
		await process_frame
		_check(main.get("active_mode") == "3d", "Returning from %s restores 3D mode" % location_id)
		_check(main.get("current_scene_id") == "village", "Village scene id is restored after %s" % location_id)
		_check(main.get("world_3d").visible == true and main.get("world_2d").visible == false, "Returning from %s restores the 3D world" % location_id)

	if failures.is_empty():
		print("True 3D two-tier HD-2D village smoke test passed")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_fail(label)


func _fail(label: String) -> void:
	failures.append("FAIL: " + label)
