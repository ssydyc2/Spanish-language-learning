extends Node2D

enum ArtLayer { BACKDROP, UPPER_STREET, LOWER_STREET, FOREGROUND }

const MAP_SIZE := Vector2(1200.0, 360.0)
const SKY_HIGH := Color("#5d91ad")
const SKY_LOW := Color("#efbb78")
const SUN_HAZE := Color("#ffd995")
const MOUNTAIN_FAR := Color("#718191")
const MOUNTAIN_MID := Color("#566b70")
const MOUNTAIN_NEAR := Color("#435b53")
const STONE_DARK := Color("#3d3e46")
const STONE := Color("#666064")
const STONE_LIGHT := Color("#908077")
const MORTAR := Color("#b19b85")
const TERRACOTTA := Color("#a4412f")
const TILE_LIGHT := Color("#d06a3e")
const TILE_DARK := Color("#672c2d")
const CREAM := Color("#e2c794")
const OCHRE := Color("#ce8c45")
const CORAL := Color("#c96350")
const TURQUOISE := Color("#4d8f91")
const TEAL_DARK := Color("#22555d")
const WOOD := Color("#4a2d2a")
const WOOD_LIGHT := Color("#80513c")
const WINDOW_LIT := Color("#ffc66e")
const WINDOW_COOL := Color("#6ea5a2")
const ROAD := Color("#978277")
const ROAD_LIGHT := Color("#c0a58e")
const ROAD_SHADOW := Color("#655d62")
const GREEN_DARK := Color("#314e43")
const GREEN := Color("#4e6c48")
const FLOWER := Color("#cf4d6f")

@export var art_layer: ArtLayer = ArtLayer.BACKDROP


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	match art_layer:
		ArtLayer.BACKDROP:
			_draw_backdrop()
		ArtLayer.UPPER_STREET:
			_draw_upper_street()
		ArtLayer.LOWER_STREET:
			_draw_lower_street()
		ArtLayer.FOREGROUND:
			_draw_foreground()


func _draw_backdrop() -> void:
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), SKY_LOW)
	for band in range(18):
		var factor := float(band) / 17.0
		draw_rect(Rect2(0, band * 7, MAP_SIZE.x, 8), SKY_HIGH.lerp(SKY_LOW, factor))
	for radius in range(54, 8, -8):
		var alpha := (1.0 - float(radius) / 60.0) * 0.045
		draw_circle(Vector2(120, 38), float(radius), Color(SUN_HAZE, alpha))
	_draw_mountain_range(84.0, 29.0, 115.0, MOUNTAIN_FAR)
	_draw_mountain_range(101.0, 41.0, 150.0, MOUNTAIN_MID)
	_draw_mountain_range(113.0, 24.0, 98.0, MOUNTAIN_NEAR)
	for x in range(18, 1200, 42):
		var height := 6 + (x / 14) % 7
		draw_rect(Rect2(x, 112 - height, 3, height), GREEN_DARK)
		draw_rect(Rect2(x - 3, 106 - height, 9, 4), GREEN)
	# A cool stone escarpment separates both playable tiers.
	draw_rect(Rect2(0, 174, 1200, 62), STONE)
	for y in range(178, 236, 10):
		var row := (y - 178) / 10
		draw_rect(Rect2(0, y, 1200, 1), STONE_DARK)
		for x in range(-16 + (15 if row % 2 else 0), 1200, 31):
			draw_rect(Rect2(x, y, 1, 10), Color("#4e4c52"))
			if (x + y) % 4 == 0:
				draw_rect(Rect2(x + 4, y + 3, 8, 2), STONE_LIGHT)
	draw_rect(Rect2(0, 174, 1200, 4), MORTAR)
	draw_rect(Rect2(0, 231, 1200, 5), STONE_DARK)


func _draw_upper_street() -> void:
	_draw_cobblestones(Rect2(0, 119, 1200, 57), Color("#a58c76"))
	draw_rect(Rect2(0, 117, 1200, 4), Color("#dfc09a"))
	draw_rect(Rect2(0, 171, 1200, 5), ROAD_SHADOW)
	_draw_upper_houses()
	_draw_school()
	_draw_stairway(PackedVector2Array([
		Vector2(300, 166), Vector2(390, 166), Vector2(472, 270), Vector2(382, 270)
	]))
	_draw_stairway(PackedVector2Array([
		Vector2(810, 166), Vector2(900, 166), Vector2(818, 270), Vector2(728, 270)
	]))


func _draw_upper_houses() -> void:
	_draw_colonial_house(Rect2(8, 66, 145, 55), TURQUOISE, 0.58, false)
	_draw_colonial_house(Rect2(155, 57, 150, 64), OCHRE, 0.46, true)
	_draw_colonial_house(Rect2(895, 60, 145, 61), CORAL, 0.52, true)
	_draw_colonial_house(Rect2(1042, 70, 150, 51), CREAM, 0.42, false)
	for x in [36, 183, 1080, 1154]:
		_draw_wall_pot(Vector2(x, 108))


func _draw_school() -> void:
	var body := Rect2(405, 35, 390, 87)
	_draw_long_shadow(body, 9)
	draw_rect(body, CREAM)
	draw_rect(Rect2(405, 110, 390, 12), STONE)
	_draw_stone_courses(Rect2(405, 110, 390, 12), 15)
	# Central Andean baroque pediment and stepped bell shoulders.
	draw_colored_polygon(PackedVector2Array([
		Vector2(494, 40), Vector2(520, 22), Vector2(555, 26), Vector2(600, 4),
		Vector2(645, 26), Vector2(680, 22), Vector2(706, 40)
	]), CREAM)
	draw_polyline(PackedVector2Array([
		Vector2(494, 40), Vector2(520, 22), Vector2(555, 26), Vector2(600, 4),
		Vector2(645, 26), Vector2(680, 22), Vector2(706, 40)
	]), Color("#f3d9a5"), 3.0, false)
	draw_rect(Rect2(520, 28, 160, 3), OCHRE)
	draw_rect(Rect2(596, 13, 8, 9), TEAL_DARK)
	draw_circle(Vector2(600, 10), 4, TILE_LIGHT)
	_draw_tiled_roof(PackedVector2Array([
		Vector2(393, 42), Vector2(807, 42), Vector2(778, 21), Vector2(704, 21),
		Vector2(680, 35), Vector2(520, 35), Vector2(496, 21), Vector2(422, 21)
	]))
	for quoin_y in range(47, 111, 10):
		draw_rect(Rect2(405, quoin_y, 9, 5), STONE_LIGHT)
		draw_rect(Rect2(786, quoin_y, 9, 5), STONE_LIGHT)
	_draw_shuttered_window(Vector2(446, 56), TURQUOISE)
	_draw_shuttered_window(Vector2(754, 56), TURQUOISE)
	for relief_x in [485.0, 715.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(relief_x, 55), Vector2(relief_x + 5, 50), Vector2(relief_x + 10, 55), Vector2(relief_x + 5, 60)
		]), OCHRE)
	# Three deep arcades create real façade rhythm instead of box windows.
	for arch_x in [455.0, 565.0, 675.0]:
		_draw_arcade(Vector2(arch_x, 70), Vector2(70, 42), CREAM, TEAL_DARK)
	# Carved timber balcony and central entry.
	_draw_timber_balcony(Rect2(530, 48, 140, 23))
	draw_rect(Rect2(577, 78, 46, 44), WOOD)
	draw_rect(Rect2(583, 83, 15, 35), WOOD_LIGHT)
	draw_rect(Rect2(602, 83, 15, 35), Color("#5d3831"))
	draw_circle(Vector2(614, 101), 2, WINDOW_LIT)
	draw_rect(Rect2(556, 54, 88, 14), WOOD)
	draw_rect(Rect2(560, 57, 80, 8), Color("#69402f"))


func _draw_lower_street() -> void:
	draw_rect(Rect2(0, 236, 1200, 26), GREEN_DARK)
	for x in range(8, 1200, 19):
		var tuft_height := 4 + (x / 19) % 5
		draw_line(Vector2(x, 260), Vector2(x - 3, 260 - tuft_height), GREEN, 2, false)
		draw_line(Vector2(x, 260), Vector2(x + 4, 258 - tuft_height), Color("#708052"), 1, false)
	_draw_cobblestones(Rect2(0, 260, 1200, 91), ROAD)
	draw_rect(Rect2(0, 258, 1200, 5), ROAD_LIGHT)
	draw_rect(Rect2(0, 347, 1200, 5), ROAD_SHADOW)
	_draw_library()
	_draw_lower_houses()
	_draw_cafe()


func _draw_library() -> void:
	var body := Rect2(102, 191, 285, 70)
	_draw_long_shadow(body, 10)
	draw_rect(body, Color("#c2b189"))
	draw_rect(Rect2(102, 242, 285, 19), STONE_DARK)
	_draw_stone_courses(Rect2(102, 242, 285, 19), 17)
	_draw_tiled_roof(PackedVector2Array([
		Vector2(91, 195), Vector2(398, 195), Vector2(372, 170), Vector2(117, 170)
	]))
	_draw_timber_balcony(Rect2(132, 201, 225, 24))
	for window_x in [139.0, 323.0]:
		_draw_shuttered_window(Vector2(window_x, 226), TURQUOISE)
	draw_rect(Rect2(222, 218, 44, 43), TEAL_DARK)
	draw_rect(Rect2(227, 224, 14, 33), Color("#33747a"))
	draw_rect(Rect2(246, 224, 14, 33), Color("#286168"))
	draw_circle(Vector2(256, 241), 2, WINDOW_LIT)
	draw_rect(Rect2(198, 199, 92, 14), WOOD)
	draw_rect(Rect2(202, 202, 84, 8), Color("#6c4534"))
	# Small carved stone diamonds reference Cusco masonry ornament.
	for x in range(113, 386, 26):
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 250), Vector2(x + 4, 246), Vector2(x + 8, 250), Vector2(x + 4, 254)
		]), STONE_LIGHT)


func _draw_lower_houses() -> void:
	_draw_colonial_house(Rect2(0, 207, 100, 54), CREAM, 0.52, false)
	_draw_colonial_house(Rect2(390, 205, 128, 56), OCHRE, 0.58, false)
	_draw_colonial_house(Rect2(520, 198, 138, 63), TURQUOISE, 0.43, true)
	_draw_colonial_house(Rect2(660, 207, 116, 54), CREAM, 0.58, false)
	_draw_colonial_house(Rect2(778, 200, 120, 61), Color("#9c7466"), 0.45, true)


func _draw_cafe() -> void:
	var body := Rect2(900, 188, 295, 73)
	_draw_long_shadow(body, 10)
	draw_rect(body, CORAL)
	draw_rect(Rect2(900, 248, 295, 13), STONE)
	_draw_stone_courses(Rect2(900, 248, 295, 13), 16)
	_draw_tiled_roof(PackedVector2Array([
		Vector2(888, 193), Vector2(1200, 193), Vector2(1173, 166), Vector2(915, 166)
	]))
	_draw_iron_balcony(Rect2(928, 197, 122, 25))
	_draw_shuttered_window(Vector2(943, 225), Color("#e0c87f"))
	draw_rect(Rect2(1021, 218, 46, 43), TEAL_DARK)
	draw_rect(Rect2(1027, 224, 15, 33), Color("#34737a"))
	draw_rect(Rect2(1046, 224, 15, 33), Color("#285c64"))
	draw_circle(Vector2(1057, 241), 2, WINDOW_LIT)
	_draw_striped_awning(Rect2(1077, 221, 102, 18))
	draw_rect(Rect2(1082, 238, 92, 23), Color("#5e4035"))
	draw_rect(Rect2(1087, 242, 35, 16), WINDOW_LIT)
	draw_rect(Rect2(1128, 242, 40, 16), Color("#7ba3a0"))
	# Bougainvillea climbs the coral façade.
	draw_line(Vector2(1182, 248), Vector2(1165, 188), WOOD, 2, false)
	for bloom in [Vector2(1174, 193), Vector2(1162, 201), Vector2(1180, 207), Vector2(1169, 216), Vector2(1186, 226)]:
		draw_rect(Rect2(bloom - Vector2(4, 3), Vector2(7, 6)), GREEN)
		draw_rect(Rect2(bloom - Vector2(1, 2), Vector2(4, 4)), FLOWER)
	draw_rect(Rect2(1007, 198, 74, 14), WOOD)
	draw_rect(Rect2(1011, 201, 66, 8), Color("#704331"))


func _draw_foreground() -> void:
	draw_rect(Rect2(0, 352, 1200, 8), Color("#273d38"))
	for x in range(0, 1200, 13):
		var color := GREEN if (x / 13) % 3 else Color("#76905a")
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 360), Vector2(x + 3, 351 - (x % 5)), Vector2(x + 6, 360)
		]), color)


func _draw_colonial_house(rect: Rect2, wall: Color, door_ratio: float, balcony: bool) -> void:
	_draw_long_shadow(rect, 7)
	draw_rect(rect, wall)
	draw_rect(Rect2(rect.position.x, rect.end.y - 9, rect.size.x, 9), STONE)
	_draw_stone_courses(Rect2(rect.position.x, rect.end.y - 9, rect.size.x, 9), 15)
	_draw_tiled_roof(PackedVector2Array([
		Vector2(rect.position.x - 5, rect.position.y + 3), Vector2(rect.end.x + 5, rect.position.y + 3),
		Vector2(rect.end.x - 10, rect.position.y - 13), Vector2(rect.position.x + 10, rect.position.y - 13)
	]))
	var door_x := rect.position.x + rect.size.x * door_ratio
	draw_rect(Rect2(door_x - 9, rect.end.y - 27, 18, 27), WOOD)
	draw_rect(Rect2(door_x - 6, rect.end.y - 23, 5, 19), WOOD_LIGHT)
	for window_x in [rect.position.x + 25.0, rect.end.x - 34.0]:
		if abs(window_x - door_x) > 22:
			_draw_shuttered_window(Vector2(window_x, rect.position.y + 22), TEAL_DARK)
	if balcony:
		_draw_timber_balcony(Rect2(rect.position.x + 20, rect.position.y + 8, rect.size.x - 40, 18))


func _draw_long_shadow(rect: Rect2, distance: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(rect.end.x, rect.position.y + 4), Vector2(rect.end.x + distance, rect.position.y + 12),
		Vector2(rect.end.x + distance, rect.end.y + distance), Vector2(rect.position.x + distance, rect.end.y + distance),
		Vector2(rect.position.x, rect.end.y)
	]), Color(0.13, 0.16, 0.25, 0.12))


func _draw_tiled_roof(points: PackedVector2Array) -> void:
	draw_colored_polygon(points, TERRACOTTA)
	draw_polyline(points + PackedVector2Array([points[0]]), TILE_DARK, 2, false)
	var min_x := int(min(points[0].x, points[3].x))
	var max_x := int(max(points[1].x, points[2].x))
	var min_y := points[2].y
	var max_y := points[0].y
	for x in range(min_x + 7, max_x, 12):
		draw_line(Vector2(x, min_y + 2), Vector2(x + 4, max_y - 2), TILE_LIGHT, 2, false)
	for y in range(int(min_y + 7), int(max_y), 8):
		draw_line(Vector2(min_x + 5, y), Vector2(max_x - 5, y), TILE_DARK, 1, false)


func _draw_stone_courses(rect: Rect2, stone_width: int) -> void:
	for y in range(int(rect.position.y), int(rect.end.y), 6):
		draw_rect(Rect2(rect.position.x, y, rect.size.x, 1), STONE_DARK)
		var shift := stone_width / 2 if ((y - int(rect.position.y)) / 6) % 2 else 0
		for x in range(int(rect.position.x) - shift, int(rect.end.x), stone_width):
			draw_rect(Rect2(x, y, 1, 6), Color("#4d4c52"))
			if (x + y) % 3 == 0:
				draw_rect(Rect2(x + 3, y + 2, 4, 1), STONE_LIGHT)


func _draw_shuttered_window(position_value: Vector2, shutter_color: Color) -> void:
	draw_rect(Rect2(position_value.x - 9, position_value.y - 10, 18, 20), WOOD)
	draw_rect(Rect2(position_value.x - 6, position_value.y - 7, 12, 14), WINDOW_COOL)
	draw_rect(Rect2(position_value.x - 13, position_value.y - 9, 4, 18), shutter_color)
	draw_rect(Rect2(position_value.x + 9, position_value.y - 9, 4, 18), shutter_color)
	for y in range(int(position_value.y - 6), int(position_value.y + 8), 4):
		draw_rect(Rect2(position_value.x - 12, y, 3, 1), Color("#80aaa0"))
		draw_rect(Rect2(position_value.x + 9, y, 3, 1), Color("#80aaa0"))


func _draw_timber_balcony(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position.x - 3, rect.end.y - 3, rect.size.x + 6, 5), WOOD)
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 4), WOOD)
	for x in range(int(rect.position.x), int(rect.end.x) + 1, 8):
		draw_rect(Rect2(x, rect.position.y + 3, 3, rect.size.y - 4), WOOD_LIGHT)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, rect.end.y - 2), Vector2(x + 3, rect.end.y + 4), Vector2(x + 6, rect.end.y - 2)
		]), WOOD)


func _draw_iron_balcony(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position.x, rect.end.y - 3, rect.size.x, 4), STONE_DARK)
	draw_line(rect.position, Vector2(rect.end.x, rect.position.y), Color("#27373b"), 2, false)
	for x in range(int(rect.position.x), int(rect.end.x) + 1, 8):
		draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), Color("#27373b"), 2, false)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 3, rect.position.y + 8), Vector2(x, rect.position.y + 4), Vector2(x + 3, rect.position.y + 8), Vector2(x, rect.position.y + 12)
		]), Color("#3d5050"))


func _draw_arcade(center_top: Vector2, size: Vector2, wall_color: Color, recess_color: Color) -> void:
	var left := center_top.x - size.x / 2.0
	var right := center_top.x + size.x / 2.0
	var top := center_top.y
	var bottom := center_top.y + size.y
	draw_rect(Rect2(left, top + 13, size.x, size.y - 13), recess_color)
	# Stepped pixels read as an arch at the deliberately low working resolution.
	draw_rect(Rect2(left + 5, top + 7, size.x - 10, 8), recess_color)
	draw_rect(Rect2(left + 11, top + 3, size.x - 22, 6), recess_color)
	draw_rect(Rect2(left + 18, top, size.x - 36, 5), recess_color)
	draw_rect(Rect2(left, top, 6, bottom - top), wall_color)
	draw_rect(Rect2(right - 6, top, 6, bottom - top), wall_color)
	draw_rect(Rect2(left + 8, bottom - 4, size.x - 16, 4), STONE_DARK)


func _draw_striped_awning(rect: Rect2) -> void:
	draw_rect(rect, CREAM)
	for x in range(int(rect.position.x), int(rect.end.x), 12):
		draw_rect(Rect2(x, rect.position.y, 6, rect.size.y), TURQUOISE)
	for x in range(int(rect.position.x), int(rect.end.x), 12):
		draw_rect(Rect2(x, rect.end.y - 2, 6, 5), TURQUOISE)


func _draw_wall_pot(position_value: Vector2) -> void:
	draw_rect(Rect2(position_value.x - 5, position_value.y, 10, 7), TERRACOTTA)
	draw_rect(Rect2(position_value.x - 3, position_value.y - 5, 6, 5), GREEN)
	draw_rect(Rect2(position_value.x - 1, position_value.y - 7, 3, 3), FLOWER)


func _draw_cobblestones(rect: Rect2, base_color: Color) -> void:
	draw_rect(rect, base_color)
	var row := 0
	for y in range(int(rect.position.y), int(rect.end.y), 9):
		var shift := 6 if row % 2 else 0
		draw_rect(Rect2(rect.position.x, y, rect.size.x, 1), ROAD_SHADOW)
		for x in range(int(rect.position.x) - shift, int(rect.end.x), 13):
			draw_rect(Rect2(x, y, 1, 9), ROAD_SHADOW)
			if (x / 13 + row) % 4 == 0:
				draw_rect(Rect2(x + 3, y + 3, 5, 2), ROAD_LIGHT)
		row += 1


func _draw_stairway(points: PackedVector2Array) -> void:
	draw_colored_polygon(points, ROAD_LIGHT)
	draw_polyline(points + PackedVector2Array([points[0]]), ROAD_SHADOW, 3, false)
	for index in range(13):
		var factor := float(index) / 12.0
		draw_line(points[0].lerp(points[3], factor), points[1].lerp(points[2], factor), ROAD_SHADOW, 2, false)
	draw_line(points[0], points[3], STONE_DARK, 4, false)
	draw_line(points[1], points[2], STONE_DARK, 4, false)
	for factor in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var left := points[0].lerp(points[3], factor)
		var right := points[1].lerp(points[2], factor)
		draw_line(left - Vector2(0, 8), left, Color("#25383b"), 2, false)
		draw_line(right - Vector2(0, 8), right, Color("#25383b"), 2, false)


func _draw_mountain_range(base_y: float, amplitude: float, period: float, color: Color) -> void:
	var points := PackedVector2Array([Vector2(0, base_y)])
	for x in range(0, 1201, 18):
		var ridge := sin(float(x) / period * TAU) * amplitude
		var detail := sin(float(x) / 31.0) * amplitude * 0.18
		points.append(Vector2(x, base_y - abs(ridge) - detail))
	points.append(Vector2(1200, 178))
	points.append(Vector2(0, 178))
	draw_colored_polygon(points, color)
