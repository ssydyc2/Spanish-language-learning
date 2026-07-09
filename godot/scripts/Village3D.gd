extends "res://scripts/Location3D.gd"

const PortalArea3DScript := preload("res://scripts/PortalArea3D.gd")
const CAMERA_OFFSET := Vector3(0.0, 14.5, 18.5)
const CAMERA_LOOK_HEIGHT := 1.15

var camera: Camera3D
var sun: DirectionalLight3D
var foliage_nodes: Array[Node3D] = []
var lantern_lights: Array[OmniLight3D] = []
var cloud_shadow: MeshInstance3D
var _time := 0.0
var _materials := {}


func _ready() -> void:
	_build_materials()
	_build_environment()
	_build_ground_and_paths()
	_build_landmarks()
	_build_fountain()
	_build_scenery()
	_build_spawns_and_portals()
	_build_camera()
	_build_dust()


func _process(delta: float) -> void:
	_time += delta
	for index in range(foliage_nodes.size()):
		var foliage := foliage_nodes[index]
		var phase := _time * 0.85 + float(index) * 0.73
		foliage.rotation.z = sin(phase) * 0.025
		foliage.rotation.x = cos(phase * 0.73) * 0.012

	for index in range(lantern_lights.size()):
		var lamp := lantern_lights[index]
		var flicker := sin(_time * 5.0 + float(index) * 1.9) * 0.08
		flicker += sin(_time * 11.0 + float(index)) * 0.025
		lamp.light_energy = 1.05 + flicker

	if cloud_shadow != null:
		cloud_shadow.position.x = -8.0 + fmod(_time * 0.55, 16.0)
		cloud_shadow.transparency = 0.76 + sin(_time * 0.24) * 0.05


func update_camera(target_position: Vector3, force := false) -> void:
	if camera == null:
		return
	var focus := clamp_camera_focus(target_position)
	var target_camera_position := focus + CAMERA_OFFSET
	if force:
		camera.global_position = target_camera_position
	else:
		camera.global_position = camera.global_position.lerp(target_camera_position, 0.09)
	camera.look_at(focus + Vector3.UP * CAMERA_LOOK_HEIGHT, Vector3.UP)


func _build_materials() -> void:
	_materials.grass = _pixel_material(Color("#667f45"), Color("#758f50"), 8, 0.98)
	_materials.stone = _pixel_material(Color("#c9a978"), Color("#dfc18e"), 6, 0.94)
	_materials.stone_dark = _pixel_material(Color("#8a6d52"), Color("#a98765"), 5, 0.96)
	_materials.stucco = _pixel_material(Color("#e7c89b"), Color("#f2d7ae"), 7, 0.9)
	_materials.stucco_warm = _pixel_material(Color("#d99165"), Color("#e7a579"), 7, 0.92)
	_materials.roof = _pixel_material(Color("#a9422c"), Color("#cc6241"), 4, 0.82)
	_materials.wood = _pixel_material(Color("#553c2c"), Color("#76523a"), 4, 0.86)
	_materials.leaf = _pixel_material(Color("#35583a"), Color("#53764a"), 6, 0.95)
	_materials.leaf_light = _pixel_material(Color("#6c8340"), Color("#8c9d55"), 6, 0.95)
	_materials.flower = _pixel_material(Color("#a73d67"), Color("#e06c8c"), 3, 0.9)
	_materials.metal = _pixel_material(Color("#263338"), Color("#405058"), 3, 0.68, 0.25)
	_materials.window = _emissive_material(Color("#ffb25c"), 2.0)
	_materials.water = _water_material()
	_materials.shadow = _transparent_material(Color(0.12, 0.08, 0.12, 0.28))


func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "MediterraneanSunset"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#806b83")
	environment.background_energy_multiplier = 0.7
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#7c7fa8")
	environment.ambient_light_energy = 0.72
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.glow_enabled = true
	environment.glow_intensity = 0.78
	environment.glow_bloom = 0.08
	environment.glow_hdr_threshold = 0.72
	environment.fog_enabled = true
	environment.fog_light_color = Color("#d3a185")
	environment.fog_light_energy = 0.65
	environment.fog_density = 0.008
	environment.fog_height = 0.0
	environment.fog_height_density = 0.06
	environment.fog_sun_scatter = 0.25
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.03
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 1.08
	world_environment.environment = environment
	add_child(world_environment)

	sun = DirectionalLight3D.new()
	sun.name = "SunsetSun"
	sun.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sun.light_color = Color("#ffc07a")
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42.0
	sun.directional_shadow_fade_start = 0.82
	sun.shadow_bias = 0.035
	add_child(sun)

	cloud_shadow = _add_box(self, Vector3(-8.0, 0.035, -1.0), Vector3(7.5, 0.015, 22.0), _materials.shadow)
	cloud_shadow.name = "DriftingCloudShadow"
	cloud_shadow.transparency = 0.78


func _build_ground_and_paths() -> void:
	_add_box(self, Vector3(0.0, -0.18, 0.0), Vector3(44.0, 0.35, 34.0), _materials.grass)

	_add_path(Vector3(0.0, 0.01, 8.0), Vector3(5.0, 0.12, 18.0), 0.0)
	_add_path(Vector3(0.0, 0.015, -5.0), Vector3(5.3, 0.12, 10.0), 0.0)
	_add_path(Vector3(-7.5, 0.02, 0.0), Vector3(13.0, 0.12, 4.2), -0.17)
	_add_path(Vector3(7.5, 0.02, 0.0), Vector3(13.0, 0.12, 4.2), 0.17)
	_add_path(Vector3(-5.0, 0.025, -5.3), Vector3(8.0, 0.12, 3.0), -0.55)
	_add_path(Vector3(5.0, 0.025, -5.3), Vector3(8.0, 0.12, 3.0), 0.55)

	var plaza := _add_cylinder(self, Vector3(0.0, 0.04, 0.0), 0.15, 6.1, _materials.stone, 32)
	plaza.name = "PlazaStonework"

	_add_collision_box("NorthBoundary", Vector3(0.0, 1.5, -17.0), Vector3(44.0, 3.0, 0.6))
	_add_collision_box("SouthBoundary", Vector3(0.0, 1.5, 17.0), Vector3(44.0, 3.0, 0.6))
	_add_collision_box("WestBoundary", Vector3(-22.0, 1.5, 0.0), Vector3(0.6, 3.0, 34.0))
	_add_collision_box("EastBoundary", Vector3(22.0, 1.5, 0.0), Vector3(0.6, 3.0, 34.0))


func _build_landmarks() -> void:
	_build_building(
		"School", Vector3(0.0, 0.65, -11.2), Vector3(12.5, 4.6, 4.8),
		_materials.stucco, "ESCUELA", "School", true
	)
	_build_building(
		"Library", Vector3(-10.2, 0.0, -1.0), Vector3(7.4, 3.9, 5.7),
		_materials.stucco_warm, "BIBLIOTECA", "Library", false
	)
	_build_building(
		"Cafe", Vector3(10.2, 0.0, -1.0), Vector3(7.4, 3.9, 5.7),
		_materials.stucco, "CAFÉ", "Cafe", false
	)

	for step_index in range(4):
		var step_size := Vector3(6.0 - float(step_index) * 0.55, 0.22, 1.0)
		var step_position := Vector3(0.0, 0.11 + float(step_index) * 0.18, -7.95 - float(step_index) * 0.45)
		_add_box(self, step_position, step_size, _materials.stone_dark)


func _build_building(building_name: String, origin: Vector3, size: Vector3, wall_material: Material, primary_label: String, secondary_label: String, elevated: bool) -> void:
	var root := Node3D.new()
	root.name = building_name
	root.position = origin
	add_child(root)

	var wall_center_y := size.y * 0.5
	_add_box(root, Vector3(0.0, wall_center_y, 0.0), size, wall_material)
	_add_collision_box(building_name + "Collision", origin + Vector3(0.0, wall_center_y, 0.0), size)

	var roof_depth := size.z * 0.64
	var roof_y := size.y + 0.62
	var roof_z := size.z * 0.26
	_add_box(root, Vector3(0.0, roof_y, -roof_z), Vector3(size.x + 0.8, 0.35, roof_depth), _materials.roof, Vector3(deg_to_rad(-27.0), 0.0, 0.0))
	_add_box(root, Vector3(0.0, roof_y, roof_z), Vector3(size.x + 0.8, 0.35, roof_depth), _materials.roof, Vector3(deg_to_rad(27.0), 0.0, 0.0))
	_add_box(root, Vector3(0.0, size.y + 1.15, 0.0), Vector3(size.x + 0.55, 0.26, 0.36), _materials.roof)

	var front_z := size.z * 0.5 + 0.035
	_add_box(root, Vector3(0.0, 1.18, front_z), Vector3(1.45, 2.35, 0.18), _materials.wood)
	_add_box(root, Vector3(0.0, 2.4, front_z + 0.02), Vector3(1.85, 0.24, 0.22), _materials.stone_dark)

	var window_y := 2.25
	for x_offset in [-size.x * 0.32, size.x * 0.32]:
		_add_box(root, Vector3(x_offset, window_y, front_z + 0.02), Vector3(1.2, 1.35, 0.14), _materials.wood)
		_add_box(root, Vector3(x_offset, window_y, front_z + 0.11), Vector3(0.82, 0.95, 0.08), _materials.window)
		_add_window_cross(root, Vector3(x_offset, window_y, front_z + 0.18))
		_add_lantern(origin + Vector3(x_offset, window_y, front_z + 0.6))

	var sign := Label3D.new()
	sign.name = "BilingualSign"
	sign.text = "%s\n%s" % [primary_label, secondary_label]
	sign.font_size = 42
	sign.outline_size = 12
	sign.modulate = Color("#ffe6b2")
	sign.outline_modulate = Color(0.18, 0.10, 0.08, 0.95)
	sign.pixel_size = 0.0085
	sign.position = Vector3(0.0, 3.55, front_z + 0.16)
	root.add_child(sign)

	if elevated:
		_add_box(root, Vector3(0.0, -0.38, 0.0), Vector3(size.x + 4.0, 0.7, size.z + 4.2), _materials.stone_dark)


func _build_fountain() -> void:
	var root := Node3D.new()
	root.name = "Fountain"
	add_child(root)
	_add_cylinder(root, Vector3(0.0, 0.28, 0.0), 0.55, 2.4, _materials.stone_dark, 24)
	_add_cylinder(root, Vector3(0.0, 0.54, 0.0), 0.12, 1.95, _materials.water, 32)
	_add_cylinder(root, Vector3(0.0, 1.15, 0.0), 1.6, 0.28, _materials.stone_dark, 18)
	_add_cylinder(root, Vector3(0.0, 1.78, 0.0), 0.12, 1.0, _materials.stone, 18)
	_add_cylinder(root, Vector3(0.0, 2.25, 0.0), 0.26, 0.68, _materials.stone, 18)
	_add_collision_cylinder("FountainCollision", Vector3(0.0, 0.5, 0.0), 2.35, 1.0)
	_build_water_spray(root)


func _build_water_spray(parent: Node3D) -> void:
	var particles := GPUParticles3D.new()
	particles.name = "WaterSpray"
	particles.position = Vector3(0.0, 2.55, 0.0)
	particles.amount = 56
	particles.lifetime = 1.35
	particles.randomness = 0.45
	particles.visibility_aabb = AABB(Vector3(-3.0, -1.0, -3.0), Vector3(6.0, 5.0, 6.0))
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.0, 1.0, 0.0)
	process.spread = 24.0
	process.initial_velocity_min = 2.3
	process.initial_velocity_max = 3.8
	process.gravity = Vector3(0.0, -4.6, 0.0)
	process.scale_min = 0.035
	process.scale_max = 0.085
	process.color = Color(0.62, 0.89, 1.0, 0.78)
	particles.process_material = process
	var droplet := QuadMesh.new()
	droplet.size = Vector2(0.06, 0.14)
	droplet.material = _transparent_material(Color(0.68, 0.9, 1.0, 0.82), true)
	particles.draw_pass_1 = droplet
	parent.add_child(particles)


func _build_scenery() -> void:
	var tree_positions := [
		Vector3(-17.0, 0.0, -11.0), Vector3(-14.5, 0.0, 7.5), Vector3(-7.3, 0.0, 9.0),
		Vector3(7.3, 0.0, 9.0), Vector3(14.5, 0.0, 7.5), Vector3(17.0, 0.0, -11.0),
		Vector3(-7.4, 0.0, -9.0), Vector3(7.4, 0.0, -9.0), Vector3(-16.0, 0.0, 0.0), Vector3(16.0, 0.0, 0.0)
	]
	for index in range(tree_positions.size()):
		_build_tree(tree_positions[index], index % 3 == 0)

	for lamp_position in [Vector3(-4.8, 0.0, 4.8), Vector3(4.8, 0.0, 4.8), Vector3(-4.8, 0.0, -4.8), Vector3(4.8, 0.0, -4.8)]:
		_build_street_lamp(lamp_position)

	for planter_position in [Vector3(-6.3, 0.0, 1.0), Vector3(6.3, 0.0, 1.0), Vector3(-2.8, 0.0, 5.8), Vector3(2.8, 0.0, 5.8)]:
		_build_planter(planter_position)


func _build_tree(position_value: Vector3, light_variant: bool) -> void:
	var root := Node3D.new()
	root.position = position_value
	root.name = "Tree"
	add_child(root)
	_add_cylinder(root, Vector3(0.0, 1.45, 0.0), 2.9, 0.32, _materials.wood, 8)
	var foliage := Node3D.new()
	foliage.position = Vector3(0.0, 3.2, 0.0)
	root.add_child(foliage)
	foliage_nodes.append(foliage)
	var leaf_material: Material = _materials.leaf_light if light_variant else _materials.leaf
	for offset in [Vector3.ZERO, Vector3(-0.7, 0.15, 0.15), Vector3(0.65, 0.0, -0.1), Vector3(0.0, 0.62, 0.0)]:
		_add_sphere(foliage, offset, Vector3(1.55, 1.15, 1.45), leaf_material)
	_add_collision_cylinder("TreeCollision", position_value + Vector3(0.0, 1.2, 0.0), 0.55, 2.4)


func _build_street_lamp(position_value: Vector3) -> void:
	var root := Node3D.new()
	root.position = position_value
	add_child(root)
	_add_cylinder(root, Vector3(0.0, 1.4, 0.0), 2.8, 0.1, _materials.metal, 8)
	_add_box(root, Vector3(0.0, 2.85, 0.0), Vector3(0.38, 0.48, 0.38), _materials.window)
	_add_box(root, Vector3(0.0, 3.16, 0.0), Vector3(0.58, 0.16, 0.58), _materials.metal, Vector3(0.0, deg_to_rad(45.0), 0.0))
	_add_lantern(position_value + Vector3(0.0, 2.85, 0.0), 5.0)


func _build_planter(position_value: Vector3) -> void:
	var root := Node3D.new()
	root.position = position_value
	add_child(root)
	_add_cylinder(root, Vector3(0.0, 0.35, 0.0), 0.7, 0.42, _materials.roof, 10)
	for angle_index in range(6):
		var angle := TAU * float(angle_index) / 6.0
		var offset := Vector3(cos(angle) * 0.34, 0.82, sin(angle) * 0.34)
		_add_sphere(root, offset, Vector3(0.28, 0.35, 0.28), _materials.flower)


func _build_spawns_and_portals() -> void:
	var spawns := Node3D.new()
	spawns.name = "SpawnPoints"
	add_child(spawns)
	_add_marker(spawns, "Start", Vector3(0.0, 0.05, 10.5))
	_add_marker(spawns, "SchoolReturn", Vector3(0.0, 0.05, -6.8))
	_add_marker(spawns, "LibraryReturn", Vector3(-10.2, 0.05, 3.25))
	_add_marker(spawns, "CafeReturn", Vector3(10.2, 0.05, 3.25))

	var portals := Node3D.new()
	portals.name = "Portals"
	add_child(portals)
	_add_portal(portals, "school-door", Vector3(0.0, 1.0, -8.1), "Escuela", "School", "Entrar", "Enter", "school", "Entry")
	_add_portal(portals, "library-door", Vector3(-10.2, 1.0, 2.45), "Biblioteca", "Library", "Entrar", "Enter", "library", "Entry")
	_add_portal(portals, "cafe-door", Vector3(10.2, 1.0, 2.45), "Café", "Cafe", "Entrar", "Enter", "cafe", "Entry")


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "HD2DCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 21.5
	camera.near = 0.2
	camera.far = 90.0
	camera.current = true
	var attributes := CameraAttributesPractical.new()
	attributes.dof_blur_far_enabled = true
	attributes.dof_blur_far_distance = 31.0
	attributes.dof_blur_far_transition = 14.0
	attributes.dof_blur_near_enabled = true
	attributes.dof_blur_near_distance = 7.0
	attributes.dof_blur_near_transition = 4.0
	attributes.dof_blur_amount = 0.08
	camera.attributes = attributes
	add_child(camera)
	update_camera(Vector3.ZERO, true)


func _build_dust() -> void:
	var particles := GPUParticles3D.new()
	particles.name = "SunsetDust"
	particles.position = Vector3(0.0, 2.2, 1.0)
	particles.amount = 34
	particles.lifetime = 8.0
	particles.randomness = 0.8
	particles.visibility_aabb = AABB(Vector3(-16.0, -2.0, -12.0), Vector3(32.0, 10.0, 28.0))
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(14.0, 3.0, 12.0)
	process.direction = Vector3(0.2, 0.15, -0.1)
	process.spread = 35.0
	process.initial_velocity_min = 0.03
	process.initial_velocity_max = 0.16
	process.gravity = Vector3.ZERO
	process.scale_min = 0.025
	process.scale_max = 0.07
	process.color = Color(1.0, 0.77, 0.42, 0.34)
	particles.process_material = process
	var speck := QuadMesh.new()
	speck.size = Vector2(0.055, 0.055)
	speck.material = _transparent_material(Color(1.0, 0.78, 0.45, 0.38), true)
	particles.draw_pass_1 = speck
	add_child(particles)


func _add_path(position_value: Vector3, size: Vector3, rotation_y: float) -> void:
	_add_box(self, position_value, size, _materials.stone, Vector3(0.0, rotation_y, 0.0))


func _add_window_cross(parent: Node3D, position_value: Vector3) -> void:
	_add_box(parent, position_value, Vector3(0.09, 1.04, 0.08), _materials.wood)
	_add_box(parent, position_value, Vector3(0.92, 0.09, 0.08), _materials.wood)


func _add_lantern(position_value: Vector3, range_value := 4.2) -> void:
	var light := OmniLight3D.new()
	light.position = position_value
	light.light_color = Color("#ff9a4f")
	light.light_energy = 1.05
	light.omni_range = range_value
	light.omni_attenuation = 1.45
	light.shadow_enabled = false
	add_child(light)
	lantern_lights.append(light)


func _add_portal(parent: Node3D, portal_id: String, position_value: Vector3, primary_title: String, secondary_title: String, primary_action: String, secondary_action: String, destination_scene: String, destination_spawn: String) -> void:
	var portal := Area3D.new()
	portal.name = portal_id
	portal.position = position_value
	portal.script = PortalArea3DScript
	portal.portal_id = portal_id
	portal.portal_title_primary = primary_title
	portal.portal_title_secondary = secondary_title
	portal.action_title_primary = primary_action
	portal.action_title_secondary = secondary_action
	portal.destination_scene = destination_scene
	portal.destination_spawn = destination_spawn
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.4, 2.0, 1.8)
	collision.shape = shape
	portal.add_child(collision)
	parent.add_child(portal)


func _add_marker(parent: Node3D, marker_name: String, position_value: Vector3) -> void:
	var marker := Marker3D.new()
	marker.name = marker_name
	marker.position = position_value
	parent.add_child(marker)


func _add_box(parent: Node3D, position_value: Vector3, size: Vector3, material: Material, rotation_value := Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	instance.mesh = mesh
	instance.position = position_value
	instance.rotation = rotation_value
	parent.add_child(instance)
	return instance


func _add_cylinder(parent: Node3D, position_value: Vector3, height: float, radius: float, material: Material, segments := 16) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.height = height
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.radial_segments = segments
	mesh.rings = 1
	mesh.material = material
	instance.mesh = mesh
	instance.position = position_value
	parent.add_child(instance)
	return instance


func _add_sphere(parent: Node3D, position_value: Vector3, scale_value: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 8
	mesh.rings = 4
	mesh.material = material
	instance.mesh = mesh
	instance.position = position_value
	instance.scale = scale_value
	parent.add_child(instance)
	return instance


func _add_collision_box(collision_name: String, position_value: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = collision_name
	body.position = position_value
	body.collision_layer = 1
	body.collision_mask = 1
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _add_collision_cylinder(collision_name: String, position_value: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.name = collision_name
	body.position = position_value
	body.collision_layer = 1
	body.collision_mask = 1
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _pixel_material(base_color: Color, accent_color: Color, cell_size: int, roughness: float, metallic := 0.0) -> StandardMaterial3D:
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	for y in range(8):
		for x in range(8):
			var checker := ((x / cell_size) + (y / cell_size)) % 2
			var color := base_color if checker == 0 else accent_color
			if (x + y * 3) % 11 == 0:
				color = color.darkened(0.08)
			image.set_pixel(x, y, color)
	var texture := ImageTexture.create_from_image(image)
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_scale = Vector3(3.0, 3.0, 3.0)
	material.roughness = roughness
	material.metallic = metallic
	return material


func _emissive_material(color: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color.darkened(0.16)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	material.roughness = 0.34
	return material


func _transparent_material(color: Color, billboard := false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = false
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED if billboard else BaseMaterial3D.BILLBOARD_DISABLED
	return material


func _water_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley;

void fragment() {
	float grid = step(0.58, fract((UV.x + TIME * 0.32) * 2.2 + sin(UV.y * 3.0)));
	vec3 deep = vec3(0.10, 0.48, 0.62);
	vec3 light = vec3(0.42, 0.83, 0.88);
	ALBEDO = mix(deep, light, grid * 0.34);
	EMISSION = light * (0.12 + grid * 0.08);
	ROUGHNESS = 0.2;
	ALPHA = 0.92;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material
