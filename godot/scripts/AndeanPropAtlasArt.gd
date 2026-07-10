extends Node2D


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	_draw_tree(Vector2(32, 72))
	_draw_lamp(Vector2(80, 72))
	_draw_planter(Vector2(120, 72))
	_draw_agave(Vector2(168, 72))
	_draw_sign(Vector2(220, 72))


func _draw_tree(base: Vector2) -> void:
	draw_rect(Rect2(base + Vector2(-6, -34), Vector2(12, 34)), Color("#51382f"))
	draw_rect(Rect2(base + Vector2(-3, -32), Vector2(4, 29)), Color("#855638"))
	draw_line(base + Vector2(0, -24), base + Vector2(-16, -43), Color("#51382f"), 4, false)
	draw_line(base + Vector2(1, -28), base + Vector2(17, -47), Color("#51382f"), 4, false)
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-29, -36), base + Vector2(-24, -55), base + Vector2(-12, -66),
		base + Vector2(6, -68), base + Vector2(25, -58), base + Vector2(30, -39),
		base + Vector2(20, -24), base + Vector2(-15, -21)
	]), Color("#29483f"))
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-18, -46), base + Vector2(-7, -62), base + Vector2(11, -60),
		base + Vector2(23, -45), base + Vector2(13, -31), base + Vector2(-8, -32)
	]), Color("#4d6b48"))
	draw_rect(Rect2(base + Vector2(-10, -57), Vector2(13, 5)), Color("#77905a"))
	draw_rect(Rect2(base + Vector2(8, -49), Vector2(8, 4)), Color("#657f51"))


func _draw_lamp(base: Vector2) -> void:
	draw_rect(Rect2(base + Vector2(-2, -39), Vector2(4, 39)), Color("#26373b"))
	draw_rect(Rect2(base + Vector2(-7, -44), Vector2(14, 11)), Color("#26373b"))
	draw_rect(Rect2(base + Vector2(-4, -42), Vector2(8, 7)), Color("#ffc46f"))
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-9, -45), base + Vector2(0, -52), base + Vector2(9, -45)
	]), Color("#35494d"))


func _draw_planter(base: Vector2) -> void:
	draw_rect(Rect2(base + Vector2(-16, -9), Vector2(32, 9)), Color("#a84d32"))
	draw_rect(Rect2(base + Vector2(-13, -15), Vector2(26, 7)), Color("#4f7542"))
	for offset in [-10.0, -3.0, 4.0, 10.0]:
		draw_rect(Rect2(base + Vector2(offset - 2, -19), Vector2(4, 4)), Color("#e76d83"))


func _draw_agave(base: Vector2) -> void:
	for tip in [Vector2(-17, -11), Vector2(-10, -24), Vector2(0, -31), Vector2(9, -25), Vector2(18, -12)]:
		draw_colored_polygon(PackedVector2Array([
			base + Vector2(-3, -2), base + tip, base + Vector2(3, -2)
		]), Color("#558475"))
	draw_rect(Rect2(base + Vector2(-11, -5), Vector2(22, 5)), Color("#6a4938"))


func _draw_sign(base: Vector2) -> void:
	draw_rect(Rect2(base + Vector2(-2, -36), Vector2(4, 36)), Color("#4a302c"))
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-18, -34), base + Vector2(12, -34), base + Vector2(18, -27),
		base + Vector2(12, -20), base + Vector2(-18, -20)
	]), Color("#7b4b32"))
	draw_rect(Rect2(base + Vector2(-14, -31), Vector2(23, 2)), Color("#d19b57"))
