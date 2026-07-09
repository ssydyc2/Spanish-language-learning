extends Node

const PLAYER_TEXTURE := "res://assets/art/player_avatar.png"
const PLAYER_RUN_TEXTURE := "res://assets/art/player_run_spritesheet.png"
const PLAYER_RUN_FRONT_TEXTURE := "res://assets/art/player_run_front_spritesheet.png"
const PLAYER_RUN_BACK_TEXTURE := "res://assets/art/player_run_back_spritesheet.png"
const PLAYER_SPRITE_HEIGHT_2D := 142.0
const PLAYER_RUN_FRAME_COUNT := 6
const CAMERA_EDGE_PADDING := 12.0
const MIN_CAMERA_ZOOM := 0.58
const MAX_CAMERA_ZOOM := 1.8
const MOVEMENT_COLLISION_LAYER := 1
const VILLAGE_SCENE := "res://scenes/locations/Village3D.tscn"

const INTERIOR_SCENES := {
	"school": "res://scenes/locations/School.tscn",
	"cafe": "res://scenes/locations/Cafe.tscn",
	"library": "res://scenes/locations/Library.tscn"
}

const INTERIOR_TITLES := {
	"school": ["Escuela del Pueblo", "Village School"],
	"cafe": ["Café del Pueblo", "Village Cafe"],
	"library": ["Biblioteca del Pueblo", "Village Library"]
}

var active_mode := "3d"
var joystick_vector := Vector2.ZERO
var facing_2d := 1.0
var camera_zoom := 1.0
var active_touch_positions := {}
var pinch_distance := 0.0
var player_is_moving := false
var transition_in_progress := false

var world_3d: Node3D
var village: Node3D
var player_3d: CharacterBody3D
var player_sprite_3d: AnimatedSprite3D
var player_shadow_3d: MeshInstance3D
var active_portal_3d: Area3D
var ignored_spawn_portal_3d: Area3D
var last_direction_3d := "down"

var world_2d: Node2D
var location_holder_2d: Node2D
var current_location_2d: Node2D
var current_scene_id := ""
var player_2d: CharacterBody2D
var player_sprite_2d: AnimatedSprite2D
var player_sprite_2d_base_scale := 1.0
var player_shadow_2d: Polygon2D
var camera_2d: Camera2D
var active_portal_2d: Area2D
var active_character_2d: Area2D
var ignored_spawn_portal_2d: Area2D

var location_primary_label: Label
var location_secondary_label: Label
var hint_panel: PanelContainer
var hint_primary_label: Label
var hint_secondary_label: Label
var interact_button: Button
var fade_rect: ColorRect
var quiz_panel: Control
var number_lesson_panel: Control
var practice_prompt_panel: PanelContainer
var practice_prompt_title: Label
var practice_prompt_body: Label
var practice_prompt_primary_button: Button
var practice_prompt_secondary_button: Button
var practice_prompt_decline_button: Button
var prompted_character_id := ""
var prompted_character_name := ""
var practice_prompt_mode := "practice"

@export var player_speed_2d := 210.0
@export var player_speed_3d := 5.2


func _ready() -> void:
	randomize()
	_build_world_3d()
	_build_world_2d()
	_build_ui()
	_load_location("village", "Start")


func _physics_process(_delta: float) -> void:
	if transition_in_progress or _ui_blocks_movement():
		_stop_players()
		return

	if active_mode == "3d":
		_update_movement_3d()
		_update_interaction_3d()
	else:
		_update_movement_2d()
		_update_interaction_2d()


func _process(_delta: float) -> void:
	if active_mode == "3d":
		_update_player_visual_3d()
		if village != null:
			village.update_camera(player_3d.global_position)
	else:
		_update_player_visual_2d()
		_update_camera_2d()


func _unhandled_input(event: InputEvent) -> void:
	if active_mode != "2d":
		return

	if event is InputEventMagnifyGesture:
		_set_zoom_2d(camera_zoom * event.factor)
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			active_touch_positions[event.index] = event.position
		else:
			active_touch_positions.erase(event.index)
		_update_pinch_state()
		return

	if event is InputEventScreenDrag and active_touch_positions.has(event.index):
		active_touch_positions[event.index] = event.position
		_update_pinch_zoom()


func _build_world_3d() -> void:
	world_3d = Node3D.new()
	world_3d.name = "World3D"
	add_child(world_3d)

	var packed_village: PackedScene = load(VILLAGE_SCENE)
	village = packed_village.instantiate()
	world_3d.add_child(village)

	player_3d = CharacterBody3D.new()
	player_3d.name = "Player3D"
	player_3d.collision_layer = MOVEMENT_COLLISION_LAYER
	player_3d.collision_mask = MOVEMENT_COLLISION_LAYER
	player_3d.floor_snap_length = 0.2
	world_3d.add_child(player_3d)

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.45
	collision.shape = capsule
	collision.position.y = 0.72
	player_3d.add_child(collision)

	player_shadow_3d = MeshInstance3D.new()
	player_shadow_3d.name = "ContactShadow"
	var shadow_mesh := QuadMesh.new()
	shadow_mesh.size = Vector2(1.05, 0.42)
	var shadow_material := StandardMaterial3D.new()
	shadow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_material.albedo_color = Color(0.08, 0.045, 0.08, 0.34)
	shadow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mesh.material = shadow_material
	player_shadow_3d.mesh = shadow_mesh
	player_shadow_3d.position = Vector3(0.0, 0.035, 0.0)
	player_shadow_3d.rotation.x = -PI / 2.0
	player_3d.add_child(player_shadow_3d)

	player_sprite_3d = AnimatedSprite3D.new()
	player_sprite_3d.name = "PixelHero"
	player_sprite_3d.sprite_frames = _build_player_sprite_frames_3d()
	player_sprite_3d.animation = "idle_down"
	player_sprite_3d.position = Vector3(0.0, 1.2, 0.0)
	player_sprite_3d.pixel_size = 0.00305
	player_sprite_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	player_sprite_3d.shaded = true
	player_sprite_3d.double_sided = true
	player_sprite_3d.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	player_sprite_3d.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	player_3d.add_child(player_sprite_3d)


func _build_world_2d() -> void:
	world_2d = Node2D.new()
	world_2d.name = "World2D"
	add_child(world_2d)

	location_holder_2d = Node2D.new()
	location_holder_2d.name = "LocationHolder"
	world_2d.add_child(location_holder_2d)

	player_2d = CharacterBody2D.new()
	player_2d.name = "Player2D"
	player_2d.collision_layer = MOVEMENT_COLLISION_LAYER
	player_2d.collision_mask = MOVEMENT_COLLISION_LAYER
	world_2d.add_child(player_2d)

	player_shadow_2d = _ellipse_polygon(Vector2(60, 18), Color(0, 0, 0, 0.28))
	player_shadow_2d.z_index = 9
	player_2d.add_child(player_shadow_2d)

	player_sprite_2d = AnimatedSprite2D.new()
	player_sprite_2d.sprite_frames = _build_player_sprite_frames_2d()
	player_sprite_2d.play("idle")
	player_sprite_2d.position = Vector2(0, -PLAYER_SPRITE_HEIGHT_2D / 2.0)
	player_sprite_2d.z_index = 20
	player_2d.add_child(player_sprite_2d)
	player_sprite_2d_base_scale = _scale_for_texture_height(load(PLAYER_TEXTURE), PLAYER_SPRITE_HEIGHT_2D)
	player_sprite_2d.scale = Vector2.ONE * player_sprite_2d_base_scale

	var collision := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 16
	collision.shape = circle
	player_2d.add_child(collision)

	camera_2d = Camera2D.new()
	camera_2d.enabled = false
	world_2d.add_child(camera_2d)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "SharedHUD"
	add_child(layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	_build_location_plaque(root)
	_build_context_controls(root)

	var quiz_script := load("res://scripts/QuizPanel.gd")
	quiz_panel = quiz_script.new()
	quiz_panel.anchor_left = 0.5
	quiz_panel.anchor_top = 0.5
	quiz_panel.anchor_right = 0.5
	quiz_panel.anchor_bottom = 0.5
	quiz_panel.offset_left = -172
	quiz_panel.offset_top = -235
	quiz_panel.offset_right = 172
	quiz_panel.offset_bottom = 235
	layer.add_child(quiz_panel)

	var number_lesson_script := load("res://scripts/NumberLessonPanel.gd")
	number_lesson_panel = number_lesson_script.new()
	number_lesson_panel.anchor_left = 0.5
	number_lesson_panel.anchor_top = 0.5
	number_lesson_panel.anchor_right = 0.5
	number_lesson_panel.anchor_bottom = 0.5
	number_lesson_panel.offset_left = -270
	number_lesson_panel.offset_top = -300
	number_lesson_panel.offset_right = 270
	number_lesson_panel.offset_bottom = 300
	number_lesson_panel.back_requested.connect(_open_course_menu)
	number_lesson_panel.closed.connect(_on_number_lesson_closed)
	layer.add_child(number_lesson_panel)

	_build_practice_prompt(layer)

	fade_rect = ColorRect.new()
	fade_rect.name = "SceneFade"
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.color = Color(0.055, 0.03, 0.055, 0.0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade_rect)


func _build_location_plaque(root: Control) -> void:
	var plaque := PanelContainer.new()
	plaque.name = "LocationPlaque"
	plaque.anchor_left = 0.0
	plaque.anchor_top = 0.0
	plaque.anchor_right = 0.0
	plaque.anchor_bottom = 0.0
	plaque.offset_left = 18
	plaque.offset_top = 16
	plaque.offset_right = 280
	plaque.offset_bottom = 86
	plaque.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.055, 0.06, 0.84), Color("#e5b76a"), 2, 7))
	root.add_child(plaque)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	plaque.add_child(margin)

	var labels := VBoxContainer.new()
	labels.add_theme_constant_override("separation", -2)
	margin.add_child(labels)

	location_primary_label = Label.new()
	location_primary_label.add_theme_font_size_override("font_size", 20)
	location_primary_label.add_theme_color_override("font_color", Color("#ffe2a4"))
	location_primary_label.add_theme_color_override("font_shadow_color", Color(0.1, 0.04, 0.02, 0.8))
	location_primary_label.add_theme_constant_override("shadow_offset_x", 2)
	location_primary_label.add_theme_constant_override("shadow_offset_y", 2)
	labels.add_child(location_primary_label)

	location_secondary_label = Label.new()
	location_secondary_label.add_theme_font_size_override("font_size", 12)
	location_secondary_label.add_theme_color_override("font_color", Color("#d9cbb7"))
	labels.add_child(location_secondary_label)


func _build_context_controls(root: Control) -> void:
	var joystick_script := load("res://scripts/VirtualJoystick.gd")
	var joystick: Control = joystick_script.new()
	joystick.name = "PixelJoystick"
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 18
	joystick.offset_top = -132
	joystick.offset_right = 130
	joystick.offset_bottom = -20
	joystick.vector_changed.connect(_on_joystick_vector_changed)
	root.add_child(joystick)

	interact_button = Button.new()
	interact_button.name = "ContextAction"
	interact_button.visible = false
	interact_button.anchor_left = 1.0
	interact_button.anchor_top = 1.0
	interact_button.anchor_right = 1.0
	interact_button.anchor_bottom = 1.0
	interact_button.offset_left = -190
	interact_button.offset_top = -92
	interact_button.offset_right = -22
	interact_button.offset_bottom = -28
	interact_button.add_theme_font_size_override("font_size", 17)
	interact_button.add_theme_color_override("font_color", Color("#fff0c2"))
	interact_button.add_theme_stylebox_override("normal", _panel_style(Color(0.16, 0.07, 0.06, 0.9), Color("#e5b76a"), 3, 8))
	interact_button.add_theme_stylebox_override("hover", _panel_style(Color(0.28, 0.11, 0.07, 0.95), Color("#ffd58d"), 3, 8))
	interact_button.add_theme_stylebox_override("pressed", _panel_style(Color(0.09, 0.04, 0.04, 0.98), Color("#fff0c2"), 3, 8))
	interact_button.pressed.connect(_use_primary_action)
	root.add_child(interact_button)

	hint_panel = PanelContainer.new()
	hint_panel.name = "ContextHint"
	hint_panel.visible = false
	hint_panel.anchor_left = 0.5
	hint_panel.anchor_top = 1.0
	hint_panel.anchor_right = 0.5
	hint_panel.anchor_bottom = 1.0
	hint_panel.offset_left = -175
	hint_panel.offset_top = -84
	hint_panel.offset_right = 175
	hint_panel.offset_bottom = -25
	hint_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.075, 0.045, 0.055, 0.82), Color(0.88, 0.68, 0.36, 0.65), 1, 6))
	root.add_child(hint_panel)

	var hint_margin := MarginContainer.new()
	hint_margin.add_theme_constant_override("margin_left", 12)
	hint_margin.add_theme_constant_override("margin_right", 12)
	hint_margin.add_theme_constant_override("margin_top", 6)
	hint_margin.add_theme_constant_override("margin_bottom", 6)
	hint_panel.add_child(hint_margin)
	var hint_box := VBoxContainer.new()
	hint_box.add_theme_constant_override("separation", -3)
	hint_margin.add_child(hint_box)
	hint_primary_label = Label.new()
	hint_primary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_primary_label.add_theme_font_size_override("font_size", 14)
	hint_primary_label.add_theme_color_override("font_color", Color("#ffe2a4"))
	hint_box.add_child(hint_primary_label)
	hint_secondary_label = Label.new()
	hint_secondary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_secondary_label.add_theme_font_size_override("font_size", 11)
	hint_secondary_label.add_theme_color_override("font_color", Color("#d8cbb9"))
	hint_box.add_child(hint_secondary_label)


func _build_practice_prompt(layer: CanvasLayer) -> void:
	practice_prompt_panel = PanelContainer.new()
	practice_prompt_panel.visible = false
	practice_prompt_panel.anchor_left = 0.5
	practice_prompt_panel.anchor_top = 0.5
	practice_prompt_panel.anchor_right = 0.5
	practice_prompt_panel.anchor_bottom = 0.5
	practice_prompt_panel.offset_left = -190
	practice_prompt_panel.offset_top = -170
	practice_prompt_panel.offset_right = 190
	practice_prompt_panel.offset_bottom = 170
	practice_prompt_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	practice_prompt_panel.add_theme_stylebox_override("panel", _panel_style(Color("#241519"), Color("#e5b76a"), 3, 10))
	layer.add_child(practice_prompt_panel)

	var margin := MarginContainer.new()
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 18)
	practice_prompt_panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)

	practice_prompt_title = Label.new()
	practice_prompt_title.add_theme_font_size_override("font_size", 23)
	practice_prompt_title.add_theme_color_override("font_color", Color("#ffe2a4"))
	box.add_child(practice_prompt_title)
	practice_prompt_body = Label.new()
	practice_prompt_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	practice_prompt_body.add_theme_font_size_override("font_size", 17)
	practice_prompt_body.add_theme_color_override("font_color", Color("#eee2d1"))
	box.add_child(practice_prompt_body)

	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 9)
	box.add_child(actions)
	practice_prompt_primary_button = _dialog_button()
	practice_prompt_primary_button.pressed.connect(_accept_practice_prompt)
	actions.add_child(practice_prompt_primary_button)
	practice_prompt_secondary_button = _dialog_button()
	practice_prompt_secondary_button.pressed.connect(_open_number_practice_menu)
	actions.add_child(practice_prompt_secondary_button)
	practice_prompt_decline_button = _dialog_button()
	practice_prompt_decline_button.pressed.connect(_decline_practice_prompt)
	actions.add_child(practice_prompt_decline_button)


func _dialog_button() -> Button:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 42
	button.add_theme_font_size_override("font_size", 15)
	return button


func _load_location(next_scene_id: String, spawn_name: String) -> void:
	if next_scene_id == "village":
		_activate_village(spawn_name)
	elif INTERIOR_SCENES.has(next_scene_id):
		_activate_interior(next_scene_id, spawn_name)
	else:
		push_warning("Unknown location: %s" % next_scene_id)


func _activate_village(spawn_name: String) -> void:
	active_mode = "3d"
	current_scene_id = "village"
	world_3d.visible = true
	world_2d.visible = false
	village.camera.current = true
	camera_2d.enabled = false
	_stop_players()
	player_3d.global_position = village.get_spawn_position(spawn_name)
	ignored_spawn_portal_3d = _find_overlapping_portal_3d()
	active_portal_3d = null
	village.update_camera(player_3d.global_position, true)
	_set_location_text(village.title_primary, village.title_secondary)
	_hide_context()


func _activate_interior(scene_id: String, spawn_name: String) -> void:
	active_mode = "2d"
	current_scene_id = scene_id
	world_3d.visible = false
	world_2d.visible = true
	village.camera.current = false
	camera_2d.enabled = true
	camera_2d.make_current()
	_stop_players()
	for child in location_holder_2d.get_children():
		child.queue_free()

	var packed_scene: PackedScene = load(INTERIOR_SCENES[scene_id])
	current_location_2d = packed_scene.instantiate()
	location_holder_2d.add_child(current_location_2d)
	camera_zoom = _minimum_camera_zoom_2d()
	_set_player_position_2d(current_location_2d.get_spawn_position(spawn_name))
	ignored_spawn_portal_2d = _find_portal_at_player_position_2d()
	var titles: Array = INTERIOR_TITLES[scene_id]
	_set_location_text(titles[0], titles[1])
	_update_camera_2d(true)
	_hide_context()


func _begin_location_change(next_scene_id: String, spawn_name: String) -> void:
	if transition_in_progress:
		return
	transition_in_progress = true
	_hide_context()
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(fade_rect, "color", Color(0.055, 0.03, 0.055, 1.0), 0.18)
	tween.tween_callback(func() -> void: _load_location(next_scene_id, spawn_name))
	tween.tween_interval(0.04)
	tween.tween_property(fade_rect, "color", Color(0.055, 0.03, 0.055, 0.0), 0.24)
	tween.tween_callback(func() -> void: transition_in_progress = false)


func _update_movement_3d() -> void:
	var input_vector := _movement_input_vector()
	player_is_moving = input_vector.length() > 0.05
	if player_is_moving:
		var direction := Vector3(input_vector.x, 0.0, input_vector.y).normalized()
		player_3d.velocity = direction * player_speed_3d
		_update_direction_3d(input_vector)
	else:
		player_3d.velocity = Vector3.ZERO
	player_3d.move_and_slide()
	player_3d.global_position.x = clamp(player_3d.global_position.x, -20.8, 20.8)
	player_3d.global_position.z = clamp(player_3d.global_position.z, -15.6, 15.6)
	player_3d.global_position.y = 0.05


func _update_direction_3d(input_vector: Vector2) -> void:
	if abs(input_vector.x) > abs(input_vector.y):
		last_direction_3d = "side"
		player_sprite_3d.flip_h = input_vector.x < 0.0
	elif input_vector.y < 0.0:
		last_direction_3d = "up"
		player_sprite_3d.flip_h = false
	else:
		last_direction_3d = "down"
		player_sprite_3d.flip_h = false


func _update_player_visual_3d() -> void:
	var target_animation := ("walk_" if player_is_moving else "idle_") + last_direction_3d
	if player_sprite_3d.animation != target_animation:
		player_sprite_3d.play(target_animation)
	var stride := sin(Time.get_ticks_msec() / 1000.0 * 13.0)
	player_sprite_3d.position.y = 1.2 + (abs(stride) * 0.045 if player_is_moving else 0.0)
	player_shadow_3d.scale = Vector3(1.0 + (abs(stride) * 0.1 if player_is_moving else 0.0), 1.0, 1.0)


func _update_interaction_3d(force := false) -> void:
	if ignored_spawn_portal_3d != null and not ignored_spawn_portal_3d.contains_body(player_3d):
		ignored_spawn_portal_3d = null
	active_portal_3d = _find_overlapping_portal_3d()
	if active_portal_3d == ignored_spawn_portal_3d:
		active_portal_3d = null

	if active_portal_3d != null:
		_show_context(
			active_portal_3d.portal_title_primary,
			active_portal_3d.portal_title_secondary,
			"%s\n%s" % [active_portal_3d.action_title_primary, active_portal_3d.action_title_secondary]
		)
	elif force or hint_panel.visible:
		_hide_context()


func _find_overlapping_portal_3d() -> Area3D:
	if village == null:
		return null
	for portal in village.get_portals():
		if portal.contains_body(player_3d):
			return portal
	return null


func _update_movement_2d() -> void:
	var input_vector := _movement_input_vector()
	player_is_moving = input_vector.length() > 0.05
	if player_is_moving:
		var direction := input_vector.normalized()
		player_2d.velocity = direction * player_speed_2d
		if abs(direction.x) > 0.05:
			facing_2d = 1.0 if direction.x > 0.0 else -1.0
	else:
		player_2d.velocity = Vector2.ZERO
	var previous_position := player_2d.global_position
	player_2d.move_and_slide()
	_clamp_player_to_map_2d()
	_constrain_player_to_walkable_area_2d(previous_position)
	player_2d.z_index = int(player_2d.global_position.y)


func _update_player_visual_2d() -> void:
	var stride := sin(Time.get_ticks_msec() / 1000.0 * 16.0)
	var squash: float = 0.975 + abs(stride) * 0.035 if player_is_moving else 1.0
	var stretch: float = 1.02 - abs(stride) * 0.025 if player_is_moving else 1.0
	if player_is_moving and player_sprite_2d.animation != "run":
		player_sprite_2d.play("run")
	elif not player_is_moving and player_sprite_2d.animation != "idle":
		player_sprite_2d.play("idle")
	player_sprite_2d.speed_scale = 1.35 if player_is_moving else 1.0
	player_sprite_2d.flip_h = facing_2d < 0.0
	player_sprite_2d.scale = Vector2(player_sprite_2d_base_scale * stretch, player_sprite_2d_base_scale * squash)
	player_sprite_2d.position.x = stride * 2.0 if player_is_moving else 0.0
	player_sprite_2d.position.y = -(PLAYER_SPRITE_HEIGHT_2D * squash) / 2.0
	player_sprite_2d.rotation_degrees = stride * 2.8 if player_is_moving else 0.0
	player_shadow_2d.scale = Vector2(1.0 + abs(stride) * 0.08, 1.0) if player_is_moving else Vector2.ONE


func _update_interaction_2d(force := false) -> void:
	if current_location_2d == null:
		return
	active_character_2d = _find_overlapping_character_2d()
	active_portal_2d = null
	if active_character_2d == null:
		if ignored_spawn_portal_2d != null and not _portal_contains_point_2d(ignored_spawn_portal_2d, player_2d.global_position):
			ignored_spawn_portal_2d = null
		active_portal_2d = _find_portal_at_player_position_2d()
		if active_portal_2d == ignored_spawn_portal_2d:
			active_portal_2d = null

	if active_character_2d != null:
		_show_context(
			"Habla con %s" % active_character_2d.character_name,
			"Talk to %s" % active_character_2d.character_name,
			"Hablar\nTalk"
		)
	elif active_portal_2d != null:
		_show_context("Volver a la plaza", "Return to the village", "Salir\nExit")
	elif force or hint_panel.visible:
		_hide_context()


func _use_primary_action() -> void:
	if active_mode == "3d" and active_portal_3d != null:
		_begin_location_change(active_portal_3d.destination_scene, active_portal_3d.destination_spawn)
	elif active_mode == "2d":
		if active_character_2d != null:
			_open_practice_prompt(active_character_2d)
		elif active_portal_2d != null:
			_begin_location_change(active_portal_2d.destination_scene, active_portal_2d.destination_spawn)


func _show_context(primary: String, secondary: String, button_text: String) -> void:
	hint_primary_label.text = primary
	hint_secondary_label.text = secondary
	hint_panel.visible = true
	interact_button.text = button_text
	interact_button.visible = true
	interact_button.disabled = false


func _hide_context() -> void:
	if hint_panel != null:
		hint_panel.visible = false
	if interact_button != null:
		interact_button.visible = false
		interact_button.disabled = true


func _set_location_text(primary: String, secondary: String) -> void:
	location_primary_label.text = primary
	location_secondary_label.text = secondary


func _stop_players() -> void:
	player_is_moving = false
	if player_3d != null:
		player_3d.velocity = Vector3.ZERO
	if player_2d != null:
		player_2d.velocity = Vector2.ZERO


func _ui_blocks_movement() -> bool:
	return quiz_panel.visible or practice_prompt_panel.visible or number_lesson_panel.visible


func _movement_input_vector() -> Vector2:
	var input_vector := joystick_vector
	if input_vector.length() < 0.05:
		input_vector = _keyboard_vector()
	return input_vector.normalized() if input_vector.length() > 1.0 else input_vector


func _keyboard_vector() -> Vector2:
	var vector := Vector2.ZERO
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		vector.x -= 1
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		vector.x += 1
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		vector.y -= 1
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		vector.y += 1
	return vector.normalized() if vector.length() > 1.0 else vector


func _on_joystick_vector_changed(vector: Vector2) -> void:
	joystick_vector = vector


func _set_player_position_2d(spawn_position: Vector2) -> void:
	player_2d.global_position = spawn_position
	player_2d.z_index = int(spawn_position.y)


func _clamp_player_to_map_2d() -> void:
	if current_location_2d == null:
		return
	var map_size: Vector2 = current_location_2d.get_world_size()
	player_2d.global_position = Vector2(
		clamp(player_2d.global_position.x, 48.0, map_size.x - 48.0),
		clamp(player_2d.global_position.y, 58.0, map_size.y - 58.0)
	)


func _constrain_player_to_walkable_area_2d(previous_position: Vector2) -> void:
	if current_location_2d == null or not current_location_2d.has_method("is_position_walkable"):
		return
	if not current_location_2d.has_walkable_areas() or current_location_2d.is_position_walkable(player_2d.global_position):
		return
	var target_position := player_2d.global_position
	var horizontal_position := Vector2(target_position.x, previous_position.y)
	var vertical_position := Vector2(previous_position.x, target_position.y)
	if current_location_2d.is_position_walkable(horizontal_position):
		player_2d.global_position = horizontal_position
	elif current_location_2d.is_position_walkable(vertical_position):
		player_2d.global_position = vertical_position
	elif current_location_2d.is_position_walkable(previous_position):
		player_2d.global_position = previous_position
	else:
		player_2d.velocity = Vector2.ZERO


func _find_overlapping_character_2d() -> Area2D:
	if current_location_2d == null:
		return null
	for character in current_location_2d.get_characters():
		if character.overlaps_body(player_2d):
			return character
	return null


func _find_portal_at_player_position_2d() -> Area2D:
	if current_location_2d == null:
		return null
	for portal in current_location_2d.get_portals():
		if _portal_contains_point_2d(portal, player_2d.global_position):
			return portal
	return null


func _portal_contains_point_2d(portal: Area2D, world_position: Vector2) -> bool:
	for collision_polygon in portal.find_children("*", "CollisionPolygon2D", true, false):
		if not collision_polygon.disabled and Geometry2D.is_point_in_polygon(collision_polygon.to_local(world_position), collision_polygon.polygon):
			return true
	return false


func _update_camera_2d(force_camera := false) -> void:
	if current_location_2d == null or active_mode != "2d":
		return
	var target := _clamped_camera_position_2d(player_2d.global_position)
	camera_2d.zoom = Vector2.ONE * camera_zoom
	if force_camera:
		camera_2d.global_position = target
	else:
		camera_2d.global_position = camera_2d.global_position.lerp(target, 0.18)


func _clamped_camera_position_2d(target: Vector2) -> Vector2:
	var map_size: Vector2 = current_location_2d.get_world_size()
	var visible_size := get_viewport().get_visible_rect().size / camera_zoom
	var center := map_size / 2.0
	var x: float = center.x if visible_size.x >= map_size.x else clamp(target.x, visible_size.x / 2.0, map_size.x - visible_size.x / 2.0)
	var y: float = center.y if visible_size.y >= map_size.y else clamp(target.y, visible_size.y / 2.0, map_size.y - visible_size.y / 2.0)
	return Vector2(x, y)


func _minimum_camera_zoom_2d() -> float:
	if current_location_2d == null:
		return MIN_CAMERA_ZOOM
	var map_size: Vector2 = current_location_2d.get_world_size()
	var viewport_size := get_viewport().get_visible_rect().size + Vector2.ONE * CAMERA_EDGE_PADDING
	return max(viewport_size.x / map_size.x, viewport_size.y / map_size.y, MIN_CAMERA_ZOOM)


func _set_zoom_2d(value: float) -> void:
	camera_zoom = clamp(value, _minimum_camera_zoom_2d(), MAX_CAMERA_ZOOM)
	_update_camera_2d(true)


func _update_pinch_state() -> void:
	pinch_distance = _current_pinch_distance()


func _update_pinch_zoom() -> void:
	var current_distance := _current_pinch_distance()
	if pinch_distance <= 0.0 or current_distance <= 0.0:
		pinch_distance = current_distance
		return
	_set_zoom_2d(camera_zoom * (current_distance / pinch_distance))
	pinch_distance = current_distance


func _current_pinch_distance() -> float:
	if active_touch_positions.size() < 2:
		return 0.0
	var touch_positions := active_touch_positions.values()
	return touch_positions[0].distance_to(touch_positions[1])


func _open_practice_prompt(character: Area2D) -> void:
	prompted_character_id = character.character_id
	prompted_character_name = character.character_name
	practice_prompt_title.text = character.character_name
	if prompted_character_id == "teacher":
		_open_teacher_course_prompt(character.greeting)
		return
	practice_prompt_mode = "practice"
	practice_prompt_body.text = "¿Quieres practicar español?\nDo you want to practice Spanish?"
	practice_prompt_primary_button.text = "Practicar / Practice"
	practice_prompt_secondary_button.visible = false
	practice_prompt_decline_button.text = "Ahora no / No thanks"
	if not character.greeting.is_empty():
		practice_prompt_body.text = "%s\n\n%s" % [character.greeting, practice_prompt_body.text]
	practice_prompt_panel.visible = true
	_hide_context()


func _accept_practice_prompt() -> void:
	if practice_prompt_mode == "teacher_intro":
		_open_course_menu()
		return
	if practice_prompt_mode == "teacher_courses":
		_open_number_practice_menu()
		return
	practice_prompt_panel.visible = false
	var character_name := prompted_character_name if not prompted_character_name.is_empty() else "Scholar"
	quiz_panel.start(character_name)


func _open_teacher_course_prompt(greeting := "") -> void:
	practice_prompt_mode = "teacher_intro"
	practice_prompt_title.text = "Profesor / Teacher"
	practice_prompt_body.text = "¿Quieres estudiar un curso?\nWould you like to study a course?"
	practice_prompt_primary_button.text = "Estudiar cursos / Course Study"
	practice_prompt_secondary_button.visible = false
	practice_prompt_decline_button.text = "Ahora no / No thanks"
	if not greeting.is_empty():
		practice_prompt_body.text = "%s\n\n%s" % [greeting, practice_prompt_body.text]
	practice_prompt_panel.visible = true
	_hide_context()


func _open_course_menu() -> void:
	if number_lesson_panel.visible:
		number_lesson_panel.visible = false
	practice_prompt_mode = "teacher_courses"
	prompted_character_id = "teacher"
	prompted_character_name = "Teacher"
	practice_prompt_title.text = "Estudio de cursos / Course Study"
	practice_prompt_body.text = "Elige un curso.\nChoose a course."
	practice_prompt_primary_button.text = "Curso de números / Number Course"
	practice_prompt_secondary_button.visible = false
	practice_prompt_decline_button.text = "Volver / Back"
	practice_prompt_panel.visible = true


func _open_number_practice_menu() -> void:
	practice_prompt_panel.visible = false
	number_lesson_panel.open_menu()


func _on_number_lesson_closed() -> void:
	_hide_context()


func _decline_practice_prompt() -> void:
	if practice_prompt_mode == "teacher_courses":
		_open_teacher_course_prompt("Bienvenidos a clase.\nWelcome to class.")
		return
	practice_prompt_panel.visible = false


func _build_player_sprite_frames_3d() -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	var side_idle: Texture2D = load(PLAYER_TEXTURE)
	var side_run: Texture2D = load(PLAYER_RUN_TEXTURE)
	var front_run: Texture2D = load(PLAYER_RUN_FRONT_TEXTURE)
	var back_run: Texture2D = load(PLAYER_RUN_BACK_TEXTURE)
	_add_idle_animation(frames, "idle_side", side_idle)
	_add_atlas_animation(frames, "walk_side", side_run, 10.0)
	_add_idle_animation(frames, "idle_down", _atlas_frame(front_run, 0))
	_add_atlas_animation(frames, "walk_down", front_run, 9.0)
	_add_idle_animation(frames, "idle_up", _atlas_frame(back_run, 0))
	_add_atlas_animation(frames, "walk_up", back_run, 9.0)
	return frames


func _add_idle_animation(frames: SpriteFrames, animation_name: String, texture: Texture2D) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, 1.0)
	frames.set_animation_loop(animation_name, true)
	frames.add_frame(animation_name, texture)


func _add_atlas_animation(frames: SpriteFrames, animation_name: String, texture: Texture2D, speed: float) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, speed)
	frames.set_animation_loop(animation_name, true)
	for frame_index in range(PLAYER_RUN_FRAME_COUNT):
		frames.add_frame(animation_name, _atlas_frame(texture, frame_index))


func _atlas_frame(texture: Texture2D, frame_index: int) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = texture
	var frame_width := float(texture.get_width()) / PLAYER_RUN_FRAME_COUNT
	frame.region = Rect2(frame_width * frame_index, 0, frame_width, texture.get_height())
	return frame


func _build_player_sprite_frames_2d() -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	var idle_texture: Texture2D = load(PLAYER_TEXTURE)
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 1.0)
	frames.set_animation_loop("idle", true)
	frames.add_frame("idle", idle_texture)
	var run_texture: Texture2D = load(PLAYER_RUN_TEXTURE)
	frames.add_animation("run")
	frames.set_animation_speed("run", 10.0)
	frames.set_animation_loop("run", true)
	for frame_index in range(PLAYER_RUN_FRAME_COUNT):
		var frame := AtlasTexture.new()
		frame.atlas = run_texture
		frame.region = Rect2(float(run_texture.get_width()) / PLAYER_RUN_FRAME_COUNT * frame_index, 0, float(run_texture.get_width()) / PLAYER_RUN_FRAME_COUNT, run_texture.get_height())
		frames.add_frame("run", frame)
	return frames


func _scale_for_texture_height(texture: Texture2D, height: float) -> float:
	if texture == null or texture.get_height() <= 0:
		return 1.0
	return height / float(texture.get_height())


func _ellipse_polygon(size: Vector2, color: Color) -> Polygon2D:
	var polygon := Polygon2D.new()
	var points := PackedVector2Array()
	for index in range(32):
		var angle := TAU * float(index) / 32.0
		points.append(Vector2(cos(angle) * size.x / 2.0, sin(angle) * size.y / 2.0))
	polygon.polygon = points
	polygon.color = color
	return polygon


func _panel_style(background: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.shadow_color = Color(0.04, 0.02, 0.03, 0.5)
	style.shadow_size = 5
	return style
