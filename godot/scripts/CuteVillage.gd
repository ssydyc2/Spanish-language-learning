extends "res://scripts/MapLocation.gd"

const PortalAreaScript := preload("res://scripts/PortalArea.gd")
const CharacterAreaScript := preload("res://scripts/CharacterArea.gd")
const BACKGROUND := preload("res://assets/art/hd_pixel/village_large.png")
const ANIMAL_TEXTURES := {
	"cat": preload("res://assets/art/hd_pixel/cat.png"),
	"dog": preload("res://assets/art/hd_pixel/dog.png"),
	"alpaca": preload("res://assets/art/hd_pixel/alpaca.png"),
}
const ANIMAL_FRAME_SIZE := Vector2i(72, 80)


func _ready() -> void:
	_build_background()
	_build_walkable_areas()
	_build_spawns()
	_build_portals()
	_build_animals()


func get_street_count() -> int:
	return 3


func get_connector_count() -> int:
	return 3


func get_street_centers() -> Vector2:
	return Vector2(405.0, 645.0)


func get_camera_target(player_position: Vector2) -> Vector2:
	return player_position.round()


func uses_immediate_player_camera() -> bool:
	return true


func _build_background() -> void:
	var sprite := Sprite2D.new()
	sprite.name = "ReferenceMatchedVillage"
	sprite.texture = BACKGROUND
	sprite.centered = false
	sprite.z_index = -300
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)


func _build_walkable_areas() -> void:
	var areas := Node2D.new()
	areas.name = "WalkableAreas"
	areas.visible = false
	add_child(areas)
	_add_walkable(areas, "MainPlaza", PackedVector2Array([
		Vector2(280, 274), Vector2(525, 226), Vector2(735, 239), Vector2(866, 217),
		Vector2(1016, 236), Vector2(1175, 220), Vector2(1272, 270), Vector2(1483, 286),
		Vector2(1615, 370), Vector2(1575, 491), Vector2(1370, 522), Vector2(1218, 575),
		Vector2(1034, 531), Vector2(878, 576), Vector2(695, 526), Vector2(480, 522),
		Vector2(335, 445)
	]))
	_add_walkable(areas, "SchoolApproach", PackedVector2Array([
		Vector2(454, 220), Vector2(604, 220), Vector2(619, 340), Vector2(432, 340)
	]))
	_add_walkable(areas, "LibraryApproach", PackedVector2Array([
		Vector2(1000, 177), Vector2(1152, 177), Vector2(1170, 319), Vector2(975, 319)
	]))
	_add_walkable(areas, "CafeApproach", PackedVector2Array([
		Vector2(1362, 296), Vector2(1545, 296), Vector2(1572, 452), Vector2(1338, 452)
	]))
	_add_walkable(areas, "WestExpansionLane", PackedVector2Array([
		Vector2(0, 500), Vector2(287, 485), Vector2(485, 570), Vector2(900, 862),
		Vector2(646, 862), Vector2(329, 675), Vector2(0, 642)
	]))
	_add_walkable(areas, "CenterExpansionLane", PackedVector2Array([
		Vector2(684, 458), Vector2(1015, 458), Vector2(1288, 862), Vector2(997, 862),
		Vector2(846, 645)
	]))
	_add_walkable(areas, "EastExpansionLane", PackedVector2Array([
		Vector2(1168, 407), Vector2(1518, 438), Vector2(1824, 498), Vector2(1824, 710),
		Vector2(1498, 662), Vector2(1324, 583)
	]))


func _add_walkable(parent: Node2D, node_name: String, points: PackedVector2Array) -> void:
	var polygon := Polygon2D.new()
	polygon.name = node_name
	polygon.polygon = points
	polygon.color = Color(0.3, 0.9, 0.5, 0.2)
	parent.add_child(polygon)


func _build_spawns() -> void:
	var spawns := Node2D.new()
	spawns.name = "SpawnPoints"
	add_child(spawns)
	_add_marker(spawns, "Start", Vector2(916, 492))
	_add_marker(spawns, "SchoolReturn", Vector2(528, 306))
	_add_marker(spawns, "LibraryReturn", Vector2(1072, 286))
	_add_marker(spawns, "CafeReturn", Vector2(1405, 405))


func _build_portals() -> void:
	var portals := Node2D.new()
	portals.name = "Portals"
	add_child(portals)
	_add_portal(portals, "school-door", Vector2(528, 267), "Escuela", "Entrar a la escuela", "school", "Entry")
	_add_portal(portals, "library-door", Vector2(1072, 238), "Biblioteca", "Entrar a la biblioteca", "library", "Entry")
	_add_portal(portals, "cafe-door", Vector2(1405, 357), "Café", "Entrar al café", "cafe", "Entry")


func _build_animals() -> void:
	var characters := Node2D.new()
	characters.name = "Characters"
	characters.y_sort_enabled = true
	add_child(characters)
	_add_animal(characters, "cat", "Michi", "Gato / Cat", Vector2(1125, 395), Vector2(14, 5))
	_add_animal(characters, "dog", "Sol", "Perro / Dog", Vector2(790, 468), Vector2(20, 7))
	_add_animal(characters, "alpaca", "Pipa", "Alpaca", Vector2(625, 382), Vector2(22, 7))


func _add_animal(parent: Node2D, character_id: String, display_name: String, role_name: String, position_value: Vector2, shadow_size: Vector2) -> void:
	var area := Area2D.new()
	area.name = character_id
	area.position = position_value
	area.z_index = int(position_value.y)
	area.set_script(CharacterAreaScript)
	area.character_id = character_id
	area.character_name = display_name
	area.role = role_name
	var interaction_shape := CollisionShape2D.new()
	var interaction_circle := CircleShape2D.new()
	interaction_circle.radius = 46
	interaction_shape.shape = interaction_circle
	interaction_shape.position = Vector2(0, -20)
	area.add_child(interaction_shape)
	var shadow := Polygon2D.new()
	shadow.name = "Shadow"
	shadow.polygon = _ellipse_points(shadow_size)
	shadow.color = Color(0.2, 0.14, 0.25, 0.3)
	area.add_child(shadow)
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.position = Vector2(0, -ANIMAL_FRAME_SIZE.y / 2.0)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 1.25)
	frames.set_animation_loop("idle", true)
	for frame_index in range(2):
		var frame := AtlasTexture.new()
		frame.atlas = ANIMAL_TEXTURES[character_id]
		frame.region = Rect2(frame_index * ANIMAL_FRAME_SIZE.x, 0, ANIMAL_FRAME_SIZE.x, ANIMAL_FRAME_SIZE.y)
		frames.add_frame("idle", frame)
	sprite.sprite_frames = frames
	sprite.play("idle")
	area.add_child(sprite)
	parent.add_child(area)


func _ellipse_points(size: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(20):
		var angle := TAU * float(index) / 20.0
		points.append(Vector2(cos(angle) * size.x / 2.0, sin(angle) * size.y / 2.0))
	return points


func _add_portal(parent: Node2D, portal_id: String, position_value: Vector2, portal_title: String, action_title: String, destination_scene: String, destination_spawn: String) -> void:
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
	collision.polygon = PackedVector2Array([Vector2(-18, -12), Vector2(18, -12), Vector2(18, 15), Vector2(-18, 15)])
	portal.add_child(collision)
	parent.add_child(portal)


func _add_marker(parent: Node2D, marker_name: String, position_value: Vector2) -> void:
	var marker := Marker2D.new()
	marker.name = marker_name
	marker.position = position_value
	parent.add_child(marker)
