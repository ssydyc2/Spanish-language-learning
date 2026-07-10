extends Control

signal vector_changed(vector: Vector2)

var knob_offset := Vector2.ZERO
var active := false
var active_touch_index := -1

@export var pad_radius := 44.0
@export var knob_radius := 16.0

func _ready() -> void:
    custom_minimum_size = Vector2(pad_radius * 2.0, pad_radius * 2.0)
    mouse_filter = Control.MOUSE_FILTER_STOP


func _draw() -> void:
    var center := size * 0.5
    var outer := _regular_polygon(center, pad_radius, 8)
    draw_colored_polygon(outer, Color(0.06, 0.10, 0.11, 0.48))
    draw_polyline(outer + PackedVector2Array([outer[0]]), Color(0.92, 0.71, 0.39, 0.78), 2.0, false)
    draw_line(center + Vector2(-pad_radius * 0.48, 0), center + Vector2(pad_radius * 0.48, 0), Color(0.96, 0.82, 0.57, 0.24), 2.0, false)
    draw_line(center + Vector2(0, -pad_radius * 0.48), center + Vector2(0, pad_radius * 0.48), Color(0.96, 0.82, 0.57, 0.24), 2.0, false)
    var knob_center := center + knob_offset
    var knob_rect := Rect2(knob_center - Vector2.ONE * knob_radius, Vector2.ONE * knob_radius * 2.0)
    draw_rect(knob_rect, Color(0.16, 0.34, 0.36, 0.92), true)
    draw_rect(knob_rect, Color(1.0, 0.82, 0.48, 0.92), false, 2.0)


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
