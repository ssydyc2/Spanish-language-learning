extends "res://scripts/Location3D.gd"

const PortalArea3DScript := preload("res://scripts/PortalArea3D.gd")
const VILLAGE_MODEL := "res://assets/models/andean_village.glb"
const STREET_ELEVATIONS := Vector2(0.0, 2.2)
const CAMERA_OFFSET := Vector3(3.35, 10.35, 16.25)
const CAMERA_HORIZONTAL_DEAD_ZONE := 1.15

var camera: Camera3D
var camera_attributes: CameraAttributesPractical
var sunlight: DirectionalLight3D
var visual_model: Node3D
var compatibility_mode := false
var camera_focus_x := 0.0
var camera_focus_initialized := false


func _ready() -> void:
	compatibility_mode = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_build_visual_model()
	_build_environment()
	_build_collision()
	_build_spawns_and_portals()
	_build_signs_and_window_lights()
	_build_camera()


func get_street_count() -> int:
	return 2


func get_connector_count() -> int:
	return 2


func get_street_elevations() -> Vector2:
	return STREET_ELEVATIONS


func update_camera(target_position: Vector3, force := false) -> void:
	if camera == null:
		return
	var layer_factor := smoothstep(0.35, 1.75, target_position.y)
	var target_x := clampf(target_position.x, camera_bounds.position.x, camera_bounds.end.x)
	if force or not camera_focus_initialized:
		camera_focus_x = target_x
		camera_focus_initialized = true
	else:
		var horizontal_offset := target_x - camera_focus_x
		if absf(horizontal_offset) > CAMERA_HORIZONTAL_DEAD_ZONE:
			camera_focus_x = target_x - signf(horizontal_offset) * CAMERA_HORIZONTAL_DEAD_ZONE
	var focus := Vector3(
		camera_focus_x,
		lerpf(0.85, 2.55, layer_factor),
		lerpf(0.35, -3.85, layer_factor)
	)
	var desired_position := focus + CAMERA_OFFSET
	var next_position := desired_position if force else camera.global_position.lerp(desired_position, 0.14)
	camera.global_position = next_position
	camera.look_at(focus, Vector3.UP)
	if camera_attributes != null:
		camera_attributes.dof_blur_far_distance = camera.global_position.distance_to(focus) + 5.0


func _build_visual_model() -> void:
	if not ResourceLoader.exists(VILLAGE_MODEL):
		push_error("Missing Blender village model: %s" % VILLAGE_MODEL)
		return
	var packed: PackedScene = load(VILLAGE_MODEL)
	visual_model = packed.instantiate()
	visual_model.name = "BlenderAndeanVillage"
	add_child(visual_model)


func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "GoldenHourEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#7ca5b2")
	environment.background_energy_multiplier = 0.68
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#7183a5")
	environment.ambient_light_energy = 0.46
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 0.94
	environment.adjustment_contrast = 1.1
	environment.adjustment_saturation = 1.08
	if not compatibility_mode:
		environment.glow_enabled = true
		environment.glow_intensity = 0.12
		environment.glow_bloom = 0.025
		environment.glow_hdr_threshold = 1.18
		environment.fog_enabled = true
		environment.fog_light_color = Color("#d7a77e")
		environment.fog_light_energy = 0.45
		environment.fog_density = 0.003
		environment.fog_sun_scatter = 0.18
	world_environment.environment = environment
	add_child(world_environment)

	sunlight = DirectionalLight3D.new()
	sunlight.name = "WarmSunFromUpperLeft"
	sunlight.rotation_degrees = Vector3(-51.0, -36.0, -8.0)
	sunlight.light_color = Color("#ffd08a")
	sunlight.light_energy = 0.9
	sunlight.shadow_enabled = true
	sunlight.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sunlight.directional_shadow_max_distance = 38.0
	sunlight.directional_shadow_fade_start = 0.9
	sunlight.shadow_bias = 0.035
	sunlight.shadow_blur = 0.45
	add_child(sunlight)


func _build_collision() -> void:
	var collision_root := Node3D.new()
	collision_root.name = "WorldCollision"
	add_child(collision_root)
	_add_static_box(collision_root, "LowerStreetSurface", Vector3(0, -0.27, 3.5), Vector3(39, 0.56, 10.5))
	_add_static_box(collision_root, "UpperStreetSurface", Vector3(0, 1.9, -7.6), Vector3(39, 0.6, 7.0))
	_add_static_box(collision_root, "UpperFrontWest", Vector3(-12.4, 1.9, -3.6), Vector3(13.2, 0.6, 1.0))
	_add_static_box(collision_root, "UpperFrontCenter", Vector3(0, 1.9, -3.6), Vector3(6.4, 0.6, 1.0))
	_add_static_box(collision_root, "UpperFrontEast", Vector3(12.4, 1.9, -3.6), Vector3(13.2, 0.6, 1.0))
	_add_static_box(collision_root, "UpperGuardWest", Vector3(-12.4, 2.78, -3.08), Vector3(13.2, 1.05, 0.24))
	_add_static_box(collision_root, "UpperGuardCenter", Vector3(0, 2.78, -3.08), Vector3(6.4, 1.05, 0.24))
	_add_static_box(collision_root, "UpperGuardEast", Vector3(12.4, 2.78, -3.08), Vector3(13.2, 1.05, 0.24))
	_add_static_box(collision_root, "WestHiddenRamp", Vector3(-4.5, 1.05, -2.35), Vector3(2.5, 0.28, 4.05), Vector3(deg_to_rad(33.0), 0, 0))
	_add_static_box(collision_root, "EastHiddenRamp", Vector3(4.5, 1.05, -2.35), Vector3(2.5, 0.28, 4.05), Vector3(deg_to_rad(33.0), 0, 0))
	for wall in [
		["RetainingWest", Vector3(-12.4, 1.1, -3.25), Vector3(13.2, 2.2, 0.72)],
		["RetainingCenter", Vector3(0, 1.1, -3.25), Vector3(6.4, 2.2, 0.72)],
		["RetainingEast", Vector3(12.4, 1.1, -3.25), Vector3(13.2, 2.2, 0.72)],
		["SchoolBlocker", Vector3(0, 4.7, -8.0), Vector3(13.5, 5.0, 4.6)],
		["LibraryBlocker", Vector3(-10, 2.1, -0.2), Vector3(7.6, 4.2, 3.25)],
		["CafeBlocker", Vector3(10, 2.0, -0.2), Vector3(7.6, 4.0, 3.25)],
		["LowerCenterBlocker", Vector3(0, 1.8, -0.2), Vector3(5.1, 3.6, 3.25)],
		["UpperWestBlocker", Vector3(-15.8, 4.1, -8.04), Vector3(5.5, 3.8, 3.88)],
		["UpperEastBlocker", Vector3(15.8, 4.05, -8.04), Vector3(5.5, 3.7, 3.88)],
		["LowerWestBlocker", Vector3(-16, 1.7, -0.25), Vector3(4.0, 3.4, 3.25)],
		["LowerEastBlocker", Vector3(16, 1.7, -0.25), Vector3(4.0, 3.4, 3.25)],
	]:
		_add_static_box(collision_root, wall[0], wall[1], wall[2])
	_add_static_box(collision_root, "WestBoundary", Vector3(-19.4, 2.0, 0), Vector3(0.6, 5.0, 22.0))
	_add_static_box(collision_root, "EastBoundary", Vector3(19.4, 2.0, 0), Vector3(0.6, 5.0, 22.0))
	_add_static_box(collision_root, "SouthBoundary", Vector3(0, 2.0, 8.8), Vector3(39, 5.0, 0.6))
	_add_static_box(collision_root, "NorthBoundary", Vector3(0, 3.0, -11.2), Vector3(39, 7.0, 0.6))


func _build_spawns_and_portals() -> void:
	var spawns := Node3D.new()
	spawns.name = "SpawnPoints"
	add_child(spawns)
	_add_marker(spawns, "Start", Vector3(0, 0.12, 5.2))
	_add_marker(spawns, "SchoolReturn", Vector3(0, 2.32, -5.25))
	_add_marker(spawns, "LibraryReturn", Vector3(-10, 0.12, 2.25))
	_add_marker(spawns, "CafeReturn", Vector3(10, 0.12, 2.25))

	var portals := Node3D.new()
	portals.name = "Portals"
	add_child(portals)
	_add_portal(portals, "school-door", Vector3(0, 3.25, -5.7), "Escuela", "School", "Entrar", "Enter", "school", "Entry")
	_add_portal(portals, "library-door", Vector3(-10, 1.0, 1.72), "Biblioteca", "Library", "Entrar", "Enter", "library", "Entry")
	_add_portal(portals, "cafe-door", Vector3(10, 1.0, 1.72), "Café", "Cafe", "Entrar", "Enter", "cafe", "Entry")


func _build_signs_and_window_lights() -> void:
	var signs := Node3D.new()
	signs.name = "ArchitectureLabels"
	add_child(signs)
	_add_label(signs, "ESCUELA", Vector3(0, 5.45, -6.16), 0.008)
	_add_label(signs, "BIBLIOTECA", Vector3(-10, 3.35, 1.47), 0.007)
	_add_label(signs, "CAFÉ", Vector3(10, 3.25, 1.47), 0.008)
	for light_data in [
		[Vector3(0, 3.6, -5.9), 4.2], [Vector3(-10, 2.0, 1.65), 3.3],
		[Vector3(10, 2.0, 1.65), 3.3], [Vector3(-14, 3.0, 3.0), 2.5],
		[Vector3(14, 3.0, 3.0), 2.5]
	]:
		var light := OmniLight3D.new()
		light.position = light_data[0]
		light.light_color = Color("#ffad62")
		light.light_energy = 0.48
		light.omni_range = light_data[1]
		light.omni_attenuation = 1.55
		light.shadow_enabled = false
		add_child(light)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "HD2DThreeQuarterCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 17.2
	camera.near = 0.2
	camera.far = 110.0
	camera.current = true
	add_child(camera)
	update_camera(Vector3.ZERO, true)


func _add_static_box(parent: Node3D, node_name: String, position_value: Vector3, size: Vector3, rotation_value := Vector3.ZERO) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position_value
	body.rotation = rotation_value
	body.collision_layer = 1
	body.collision_mask = 1
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)


func _add_marker(parent: Node3D, marker_name: String, position_value: Vector3) -> void:
	var marker := Marker3D.new()
	marker.name = marker_name
	marker.position = position_value
	parent.add_child(marker)


func _add_portal(parent: Node3D, portal_id: String, position_value: Vector3, primary_title: String, secondary_title: String, primary_action: String, secondary_action: String, destination_scene: String, destination_spawn: String) -> void:
	var portal := Area3D.new()
	portal.name = portal_id
	portal.position = position_value
	portal.set_script(PortalArea3DScript)
	portal.portal_id = portal_id
	portal.portal_title_primary = primary_title
	portal.portal_title_secondary = secondary_title
	portal.action_title_primary = primary_action
	portal.action_title_secondary = secondary_action
	portal.destination_scene = destination_scene
	portal.destination_spawn = destination_spawn
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 2.0, 1.5)
	collision.shape = shape
	portal.add_child(collision)
	parent.add_child(portal)


func _add_label(parent: Node3D, text_value: String, position_value: Vector3, pixel_size_value: float) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = position_value
	label.font_size = 44
	label.outline_size = 8
	label.modulate = Color("#ffe0a0")
	label.outline_modulate = Color(0.08, 0.045, 0.05, 0.95)
	label.pixel_size = pixel_size_value
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)
