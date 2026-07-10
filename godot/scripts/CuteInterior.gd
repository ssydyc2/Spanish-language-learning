extends "res://scripts/MapLocation.gd"

const PortalAreaScript := preload("res://scripts/PortalArea.gd")
const CharacterAreaScript := preload("res://scripts/CharacterArea.gd")
const BACKGROUNDS := {
	"school": preload("res://assets/art/hd_pixel/school.png"),
	"cafe": preload("res://assets/art/hd_pixel/cafe.png"),
	"library": preload("res://assets/art/hd_pixel/library.png"),
}
const NPC_TEXTURES := {
	"teacher": preload("res://assets/art/hd_pixel/teacher.png"),
	"scholar": preload("res://assets/art/hd_pixel/scholar.png"),
}
const NPC_FRAME_SIZE := Vector2i(56, 72)

@export_enum("school", "cafe", "library") var room_kind := "school"


func _ready() -> void:
	_build_background()
	_build_walkable_area()
	_build_collision()
	_build_spawns_and_portal()
	_build_characters()


func _build_background() -> void:
	var sprite := Sprite2D.new()
	sprite.name = "ReferenceMatchedInterior"
	sprite.texture = BACKGROUNDS[room_kind]
	sprite.centered = false
	sprite.z_index = -300
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)


func _build_walkable_area() -> void:
	var areas := Node2D.new()
	areas.name = "WalkableAreas"
	areas.visible = false
	add_child(areas)
	var polygon := Polygon2D.new()
	polygon.name = "RoomFloor"
	polygon.polygon = PackedVector2Array([
		Vector2(62, 112), Vector2(782, 112), Vector2(818, 366), Vector2(26, 366)
	])
	areas.add_child(polygon)


func _build_collision() -> void:
	var collision := Node2D.new()
	collision.name = "Collision"
	add_child(collision)
	var furniture := StaticBody2D.new()
	furniture.name = "FurnitureBlockers"
	furniture.collision_layer = 1
	furniture.collision_mask = 1
	collision.add_child(furniture)
	var rects: Array[Rect2]
	match room_kind:
		"school":
			rects = [
				Rect2(340, 96, 164, 84), Rect2(164, 66, 116, 110), Rect2(548, 54, 108, 105),
				Rect2(229, 180, 82, 74), Rect2(365, 173, 91, 78), Rect2(533, 182, 88, 72),
				Rect2(276, 258, 87, 77), Rect2(481, 258, 88, 77)
			]
		"library":
			rects = [
				Rect2(79, 53, 155, 128), Rect2(600, 55, 166, 130), Rect2(338, 111, 177, 127),
				Rect2(164, 210, 170, 105), Rect2(554, 211, 170, 108)
			]
		"cafe":
			rects = [
				Rect2(211, 58, 438, 119), Rect2(211, 184, 136, 101), Rect2(501, 181, 137, 104),
				Rect2(125, 260, 134, 98), Rect2(586, 258, 135, 99)
			]
	for index in range(rects.size()):
		var shape := CollisionShape2D.new()
		shape.name = "Furniture%d" % index
		var box := RectangleShape2D.new()
		box.size = rects[index].size
		shape.shape = box
		shape.position = rects[index].get_center()
		furniture.add_child(shape)


func _build_spawns_and_portal() -> void:
	var spawns := Node2D.new()
	spawns.name = "SpawnPoints"
	add_child(spawns)
	var entry := Marker2D.new()
	entry.name = "Entry"
	entry.position = Vector2(422, 345)
	spawns.add_child(entry)
	var portals := Node2D.new()
	portals.name = "Portals"
	add_child(portals)
	var portal := Area2D.new()
	portal.name = "%s-exit" % room_kind
	portal.position = Vector2(422, 370)
	portal.set_script(PortalAreaScript)
	portal.portal_id = "%s-exit" % room_kind
	portal.portal_title = "Pueblo Español"
	portal.action_title = "Salir"
	portal.destination_scene = "village"
	portal.destination_spawn = "%sReturn" % room_kind.capitalize()
	var portal_shape := CollisionPolygon2D.new()
	portal_shape.polygon = PackedVector2Array([Vector2(-28, -13), Vector2(28, -13), Vector2(28, 14), Vector2(-28, 14)])
	portal.add_child(portal_shape)
	portals.add_child(portal)


func _build_characters() -> void:
	var characters := Node2D.new()
	characters.name = "Characters"
	characters.y_sort_enabled = true
	add_child(characters)
	if room_kind == "school":
		_add_character(characters, "teacher", "Teacher", "Spanish Teacher", "Bienvenidos a clase.\nWelcome to class.", Vector2(422, 194))
	elif room_kind == "library":
		_add_character(characters, "scholar", "Scholar", "Spanish Tutor", "Bienvenido a la biblioteca.\nWelcome to the library.", Vector2(422, 274))


func _add_character(parent: Node2D, character_id: String, display_name: String, role_name: String, greeting_text: String, position_value: Vector2) -> void:
	var area := Area2D.new()
	area.name = character_id
	area.position = position_value
	area.z_index = int(position_value.y)
	area.set_script(CharacterAreaScript)
	area.character_id = character_id
	area.character_name = display_name
	area.role = role_name
	area.greeting = greeting_text
	var interaction_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 48
	interaction_shape.shape = circle
	interaction_shape.position = Vector2(0, -18)
	area.add_child(interaction_shape)
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([Vector2(-11, -3), Vector2(11, -3), Vector2(14, 0), Vector2(11, 3), Vector2(-11, 3), Vector2(-14, 0)])
	shadow.color = Color(0.2, 0.14, 0.25, 0.32)
	area.add_child(shadow)
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.position = Vector2(0, -36)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 1.5)
	frames.set_animation_loop("idle", true)
	for frame_index in range(2):
		var frame := AtlasTexture.new()
		frame.atlas = NPC_TEXTURES[character_id]
		frame.region = Rect2(frame_index * NPC_FRAME_SIZE.x, 0, NPC_FRAME_SIZE.x, NPC_FRAME_SIZE.y)
		frames.add_frame("idle", frame)
	sprite.sprite_frames = frames
	sprite.play("idle")
	area.add_child(sprite)
	parent.add_child(area)
