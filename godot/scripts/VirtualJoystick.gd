extends Control

signal vector_changed(vector: Vector2)

var knob_offset := Vector2.ZERO
var active := false
var active_touch_index := -1

@export var pad_radius := 56.0
@export var knob_radius := 21.0

func _ready() -> void:
    custom_minimum_size = Vector2(pad_radius * 2.0, pad_radius * 2.0)
    mouse_filter = Control.MOUSE_FILTER_STOP


func _draw() -> void:
    var center := size * 0.5
    var outer := _regular_polygon(center, pad_radius, 12)
    var inner := _regular_polygon(center, pad_radius * 0.7, 12)
    var knob := _regular_polygon(center + knob_offset, knob_radius, 8)
    draw_colored_polygon(outer, Color(0.08, 0.035, 0.045, 0.7))
    draw_polyline(outer + PackedVector2Array([outer[0]]), Color(0.9, 0.67, 0.34, 0.62), 2.0, false)
    draw_colored_polygon(inner, Color(0.88, 0.64, 0.32, 0.08))
    draw_line(center + Vector2(-pad_radius * 0.44, 0), center + Vector2(pad_radius * 0.44, 0), Color(1, 0.86, 0.6, 0.15), 2.0, false)
    draw_line(center + Vector2(0, -pad_radius * 0.44), center + Vector2(0, pad_radius * 0.44), Color(1, 0.86, 0.6, 0.15), 2.0, false)
    draw_colored_polygon(knob, Color(0.58, 0.25, 0.14, 0.96))
    draw_polyline(knob + PackedVector2Array([knob[0]]), Color(1.0, 0.84, 0.5, 0.88), 2.0, false)


func _regular_polygon(center: Vector2, radius: float, sides: int) -> PackedVector2Array:
    var points := PackedVector2Array()
    for index in range(sides):
        var angle := -PI / 2.0 + TAU * float(index) / float(sides)
        points.append(center + Vector2(cos(angle), sin(angle)) * radius)
    return points


func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            active = true
            _set_from_local_position(event.position)
        else:
            _release()
        accept_event()
        return

    if event is InputEventMouseMotion and active:
        _set_from_local_position(event.position)
        accept_event()
        return

    if event is InputEventScreenTouch:
        if event.pressed and active_touch_index == -1:
            active_touch_index = event.index
            active = true
            _set_from_local_position(event.position)
        elif not event.pressed and event.index == active_touch_index:
            active_touch_index = -1
            _release()
        accept_event()
        return

    if event is InputEventScreenDrag and event.index == active_touch_index:
        _set_from_local_position(event.position)
        accept_event()


func _set_from_local_position(local_position: Vector2) -> void:
    var raw := local_position - size * 0.5
    knob_offset = raw.limit_length(pad_radius)
    vector_changed.emit(knob_offset / pad_radius)
    queue_redraw()


func _release() -> void:
    active = false
    knob_offset = Vector2.ZERO
    vector_changed.emit(Vector2.ZERO)
    queue_redraw()
