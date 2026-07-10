extends Node2D

@export var scene_id := ""
@export var title := ""
@export_multiline var subtitle := ""
@export_multiline var default_status := ""
@export var map_size := Vector2(1254, 1254)
@export var default_camera_zoom := 0.0
@export var minimum_camera_zoom := 0.58
@export var movement_scale := Vector2.ONE
@export var depth_y_range := Vector2.ZERO
@export var depth_scale_range := Vector2.ONE
@export var allow_camera_zoom := true

func get_spawn_position(spawn_name: String) -> Vector2:
	var spawns := get_node_or_null("SpawnPoints")
	if spawns != null:
		var spawn := spawns.get_node_or_null(spawn_name)
		if spawn is Node2D:
			return spawn.global_position

	return global_position + get_world_size() / 2.0


func get_world_size() -> Vector2:
	return Vector2(map_size.x * abs(global_scale.x), map_size.y * abs(global_scale.y))


func get_default_camera_zoom(fallback_zoom: float) -> float:
	return default_camera_zoom if default_camera_zoom > 0.0 else fallback_zoom


func get_minimum_camera_zoom(fallback_zoom: float) -> float:
	return maxf(minimum_camera_zoom, fallback_zoom)


func get_movement_scale() -> Vector2:
	return movement_scale


func is_camera_zoom_allowed() -> bool:
	return allow_camera_zoom


func get_actor_depth_scale(world_y: float) -> float:
	if depth_y_range.x >= depth_y_range.y or depth_scale_range.x == depth_scale_range.y:
		return 1.0
	var local_y := (world_y - global_position.y) / maxf(absf(global_scale.y), 0.0001)
	var factor := inverse_lerp(depth_y_range.x, depth_y_range.y, local_y)
	return lerpf(depth_scale_range.x, depth_scale_range.y, clampf(factor, 0.0, 1.0))


func get_portals() -> Array:
	return _area_children("Portals")


func get_characters() -> Array:
	return _area_children("Characters")


func has_walkable_areas() -> bool:
	return not get_walkable_areas().is_empty()


func is_position_walkable(world_position: Vector2) -> bool:
	var walkable_areas := get_walkable_areas()
	if walkable_areas.is_empty():
		return true

	for area in walkable_areas:
		if Geometry2D.is_point_in_polygon(area.to_local(world_position), area.polygon):
			return true

	return false


func get_walkable_areas() -> Array:
	var areas := []
	var container := get_node_or_null("WalkableAreas")
	if container == null:
		return areas

	for child in container.get_children():
		if child is Polygon2D:
			areas.append(child)
	return areas


func _area_children(container_name: String) -> Array:
	var areas := []
	var container := get_node_or_null(container_name)
	if container == null:
		return areas

	for child in container.get_children():
		if child is Area2D:
			areas.append(child)
	return areas
