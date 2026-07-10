extends "res://scripts/MapLocation.gd"

const PortalAreaScript := preload("res://scripts/PortalArea.gd")
const BACKDROP_TEXTURE := preload("res://assets/art/village/andean_backdrop.png")
const UPPER_STREET_TEXTURE := preload("res://assets/art/village/andean_upper_street.png")
const LOWER_STREET_TEXTURE := preload("res://assets/art/village/andean_lower_street.png")
const FOREGROUND_TEXTURE := preload("res://assets/art/village/andean_foreground.png")
const PROP_ATLAS_TEXTURE := preload("res://assets/art/village/andean_props.png")

const UPPER_STREET_Y := 145.0
const LOWER_STREET_Y := 295.0


func _ready() -> void:
	_build_art_layers()
	_build_walkable_areas()
	_build_spawns()
	_build_portals()
	_build_depth_props()
	_build_lighting()
	_build_architecture_labels()


func get_street_count() -> int:
	return 2


func get_connector_count() -> int:
	return 2


func get_street_centers() -> Vector2:
	return Vector2(UPPER_STREET_Y, LOWER_STREET_Y)


func get_camera_target(player_position: Vector2) -> Vector2:
	var layer_factor := clampf(inverse_lerp(UPPER_STREET_Y, LOWER_STREET_Y, player_position.y), 0.0, 1.0)
	return Vector2(player_position.x, lerpf(100.0, 262.5, layer_factor))


func _build_art_layers() -> void:
	var layers := Node2D.new()
	layers.name = "AndeanArtLayers"
	add_child(layers)
	_add_art_layer(layers, "MountainBackdrop", BACKDROP_TEXTURE, -300)
	_add_art_layer(layers, "UpperArchitecture", UPPER_STREET_TEXTURE, -220)
	_add_art_layer(layers, "LowerArchitecture", LOWER_STREET_TEXTURE, -120)
	_add_art_layer(layers, "ForegroundEdge", FOREGROUND_TEXTURE, 1000)


func _add_art_layer(parent: Node2D, node_name: String, texture: Texture2D, depth: int) -> void:
	var layer := Sprite2D.new()
	layer.name = node_name
	layer.texture = texture
	layer.centered = false
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.z_index = depth
	parent.add_child(layer)


func _build_walkable_areas() -> void:
	var areas := Node2D.new()
	areas.name = "WalkableAreas"
	areas.visible = false
	add_child(areas)
	_add_walkable_polygon(areas, "UpperStreet", PackedVector2Array([
		Vector2(20, 122.5), Vector2(1180, 122.5), Vector2(1180, 175), Vector2(20, 175)
	]))
	_add_walkable_polygon(areas, "LowerStreet", PackedVector2Array([
		Vector2(20, 260), Vector2(1180, 260), Vector2(1180, 340), Vector2(20, 340)
	]))
	_add_walkable_polygon(areas, "WestConnector", PackedVector2Array([
		Vector2(300, 165), Vector2(390, 165), Vector2(472.5, 270), Vector2(382.5, 270)
	]))
	_add_walkable_polygon(areas, "EastConnector", PackedVector2Array([
		Vector2(810, 165), Vector2(900, 165), Vector2(817.5, 270), Vector2(727.5, 270)
	]))


func _add_walkable_polygon(parent: Node2D, node_name: String, points: PackedVector2Array) -> void:
	var polygon := Polygon2D.new()
	polygon.name = node_name
	polygon.polygon = points
	polygon.color = Color(0.2, 0.95, 0.45, 0.2)
	parent.add_child(polygon)


func _build_spawns() -> void:
	var spawns := Node2D.new()
	spawns.name = "SpawnPoints"
	add_child(spawns)
	_add_marker(spawns, "Start", Vector2(600, LOWER_STREET_Y))
	_add_marker(spawns, "SchoolReturn", Vector2(600, UPPER_STREET_Y))
	_add_marker(spawns, "LibraryReturn", Vector2(244, 285))
	_add_marker(spawns, "CafeReturn", Vector2(1044, 285))


func _build_portals() -> void:
	var portals := Node2D.new()
	portals.name = "Portals"
	add_child(portals)
	_add_portal(portals, "school-door", Vector2(600, 126.5), "Escuela", "Entrar a la escuela", "school", "Entry")
	_add_portal(portals, "library-door", Vector2(244, 260), "Biblioteca", "Entrar a la biblioteca", "library", "Entry")
	_add_portal(portals, "cafe-door", Vector2(1044, 260), "Café", "Entrar al café", "cafe", "Entry")
	var characters := Node2D.new()
	characters.name = "Characters"
	add_child(characters)


func _add_portal(
	parent: Node2D,
	portal_id: String,
	position_value: Vector2,
	portal_title: String,
	action_title: String,
	destination_scene: String,
	destination_spawn: String
) -> void:
	var portal := Area2D.new()
	portal.name = portal_id
	portal.position = position_value
	portal.set_script(PortalAreaScript)
	portal.portal_id = portal_id
	portal.portal_title = portal_title
	portal.action_title = action_title
	portal.destination_scene = destination_scene
	portal.destination_spawn = destination_spawn
	var collision := CollisionPolygon2D.new()
	collision.polygon = PackedVector2Array([
		Vector2(-26, -14), Vector2(26, -14), Vector2(26, 17), Vector2(-26, 17)
	])
	portal.add_child(collision)
	parent.add_child(portal)


func _add_marker(parent: Node2D, marker_name: String, position_value: Vector2) -> void:
	var marker := Marker2D.new()
	marker.name = marker_name
	marker.position = position_value
	parent.add_child(marker)


func _build_depth_props() -> void:
	var props := Node2D.new()
	props.name = "DepthProps"
	add_child(props)
	for tree_position in [Vector2(48, 336), Vector2(560, 332), Vector2(1155, 336), Vector2(180, 172), Vector2(1015, 172)]:
		_add_tree(props, tree_position)
	for lamp_position in [Vector2(130, 315), Vector2(490, 315), Vector2(710, 315), Vector2(1120, 315), Vector2(270, 165), Vector2(935, 165)]:
		_add_lamp(props, lamp_position)
	for planter_position in [Vector2(345, 307), Vector2(855, 307), Vector2(520, 164), Vector2(680, 164)]:
		_add_planter(props, planter_position)
	for agave_position in [Vector2(410, 332), Vector2(790, 332), Vector2(75, 169), Vector2(1125, 169)]:
		_add_agave(props, agave_position)


func _add_tree(parent: Node2D, position_value: Vector2) -> void:
	var root := Node2D.new()
	root.name = "PixelTree"
	root.position = position_value
	root.z_index = int(position_value.y)
	parent.add_child(root)
	_add_prop_sprite(root, Rect2(0, 0, 64, 72), Vector2(-32, -72))


func _add_lamp(parent: Node2D, position_value: Vector2) -> void:
	var root := Node2D.new()
	root.name = "PixelLamp"
	root.position = position_value
	root.z_index = int(position_value.y)
	parent.add_child(root)
	_add_prop_sprite(root, Rect2(64, 8, 32, 64), Vector2(-16, -64))


func _add_planter(parent: Node2D, position_value: Vector2) -> void:
	var root := Node2D.new()
	root.name = "PixelPlanter"
	root.position = position_value
	root.z_index = int(position_value.y)
	parent.add_child(root)
	_add_prop_sprite(root, Rect2(96, 40, 48, 32), Vector2(-24, -32))


func _add_agave(parent: Node2D, position_value: Vector2) -> void:
	var root := Node2D.new()
	root.name = "PixelAgave"
	root.position = position_value
	root.z_index = int(position_value.y)
	parent.add_child(root)
	_add_prop_sprite(root, Rect2(144, 24, 48, 48), Vector2(-24, -48))


func _add_prop_sprite(parent: Node2D, region: Rect2, offset: Vector2) -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = PROP_ATLAS_TEXTURE
	atlas.region = region
	var sprite := Sprite2D.new()
	sprite.texture = atlas
	sprite.centered = false
	sprite.position = offset
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(sprite)


func _build_lighting() -> void:
	var lighting := Node2D.new()
	lighting.name = "GoldenHourLighting"
	add_child(lighting)

	var ambient := CanvasModulate.new()
	ambient.name = "CoolAmbient"
	ambient.color = Color("#a4aec0")
	lighting.add_child(ambient)

	var sunlight := DirectionalLight2D.new()
	sunlight.name = "WarmSunFromUpperLeft"
	sunlight.rotation_degrees = -42.0
	sunlight.color = Color("#ffd08a")
	sunlight.energy = 0.72
	sunlight.shadow_enabled = true
	sunlight.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	lighting.add_child(sunlight)

	var occluders := Node2D.new()
	occluders.name = "ArchitectureOccluders"
	lighting.add_child(occluders)
	_add_occluder(occluders, "SchoolRoof", PackedVector2Array([
		Vector2(393, 42), Vector2(807, 42), Vector2(778, 21), Vector2(704, 21),
		Vector2(680, 35), Vector2(600, 4), Vector2(520, 35), Vector2(496, 21), Vector2(422, 21)
	]))
	_add_occluder(occluders, "LibraryRoof", PackedVector2Array([
		Vector2(91, 195), Vector2(398, 195), Vector2(372, 170), Vector2(117, 170)
	]))
	_add_occluder(occluders, "CafeRoof", PackedVector2Array([
		Vector2(888, 193), Vector2(1200, 193), Vector2(1173, 166), Vector2(915, 166)
	]))
	_add_occluder(occluders, "RetainingWall", PackedVector2Array([
		Vector2(0, 174), Vector2(296, 174), Vector2(374, 236), Vector2(0, 236)
	]))
	for tree_data in [
		["WestTree", Vector2(48, 336)], ["CenterTree", Vector2(560, 332)],
		["EastTree", Vector2(1155, 336)], ["UpperWestTree", Vector2(180, 172)],
		["UpperEastTree", Vector2(1015, 172)]
	]:
		_add_tree_occluder(occluders, tree_data[0], tree_data[1])

	var glows := Node2D.new()
	glows.name = "WindowAndLampGlow"
	lighting.add_child(glows)
	for window_position in [Vector2(600, 98), Vector2(244, 239), Vector2(1044, 239), Vector2(1127, 249)]:
		_add_point_glow(glows, window_position, 0.34, 0.34)
	for lamp_position in [Vector2(130, 274), Vector2(490, 274), Vector2(710, 274), Vector2(1120, 274), Vector2(270, 121), Vector2(935, 121)]:
		_add_point_glow(glows, lamp_position, 0.26, 0.22)


func _add_occluder(parent: Node2D, node_name: String, points: PackedVector2Array) -> void:
	var occluder := LightOccluder2D.new()
	occluder.name = node_name
	var polygon := OccluderPolygon2D.new()
	polygon.polygon = points
	polygon.cull_mode = OccluderPolygon2D.CULL_DISABLED
	occluder.occluder = polygon
	parent.add_child(occluder)


func _add_tree_occluder(parent: Node2D, node_name: String, position_value: Vector2) -> void:
	var points := PackedVector2Array([
		position_value + Vector2(-26, -42), position_value + Vector2(-18, -59),
		position_value + Vector2(0, -66), position_value + Vector2(22, -56),
		position_value + Vector2(29, -37), position_value + Vector2(13, -20),
		position_value + Vector2(-13, -21)
	])
	_add_occluder(parent, node_name, points)


func _add_point_glow(parent: Node2D, position_value: Vector2, energy_value: float, scale_value: float) -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 0.70, 0.30, 0.76))
	gradient.set_color(1, Color(1.0, 0.45, 0.12, 0.0))
	var texture := GradientTexture2D.new()
	texture.width = 64
	texture.height = 64
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.gradient = gradient
	var light := PointLight2D.new()
	light.position = position_value
	light.texture = texture
	light.texture_scale = scale_value
	light.color = Color("#ffbd66")
	light.energy = energy_value
	light.shadow_enabled = false
	parent.add_child(light)


func _build_architecture_labels() -> void:
	var labels := Node2D.new()
	labels.name = "ArchitectureLabels"
	labels.z_index = -105
	add_child(labels)
	_add_architecture_label(labels, "ESCUELA", Rect2(556, 56, 88, 10))
	_add_architecture_label(labels, "BIBLIOTECA", Rect2(198, 201, 92, 9))
	_add_architecture_label(labels, "CAFÉ", Rect2(1007, 200, 74, 9))


func _add_architecture_label(parent: Node2D, text_value: String, rect: Rect2) -> void:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.text = text_value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 7)
	label.add_theme_color_override("font_color", Color("#ffe1a0"))
	label.add_theme_color_override("font_outline_color", Color("#2c1d23"))
	label.add_theme_constant_override("outline_size", 1)
	label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(label)
