extends Node3D

@export var scene_id := ""
@export var title_primary := ""
@export var title_secondary := ""
@export_multiline var default_status_primary := ""
@export_multiline var default_status_secondary := ""
@export var camera_bounds := AABB(Vector3(-15.5, 0.0, -5.0), Vector3(31.0, 3.0, 10.0))


func get_spawn_position(spawn_name: String) -> Vector3:
	var spawns := get_node_or_null("SpawnPoints")
	if spawns != null:
		var spawn := spawns.get_node_or_null(spawn_name)
		if spawn is Node3D:
			return spawn.global_position
	return global_position


func get_portals() -> Array:
	var result := []
	var container := get_node_or_null("Portals")
	if container == null:
		return result
	for child in container.get_children():
		if child is Area3D:
			result.append(child)
	return result


func clamp_camera_focus(world_position: Vector3) -> Vector3:
	return Vector3(
		clampf(world_position.x, camera_bounds.position.x, camera_bounds.end.x),
		clampf(world_position.y, camera_bounds.position.y, camera_bounds.end.y),
		clampf(world_position.z, camera_bounds.position.z, camera_bounds.end.z)
	)
