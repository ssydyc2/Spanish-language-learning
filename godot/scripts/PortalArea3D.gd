extends Area3D

const MOVEMENT_COLLISION_LAYER := 1
const INTERACTION_COLLISION_LAYER := 2

@export var portal_id := ""
@export var portal_title_primary := ""
@export var portal_title_secondary := ""
@export var action_title_primary := ""
@export var action_title_secondary := ""
@export var destination_scene := ""
@export var destination_spawn := "Start"


func _ready() -> void:
	collision_layer = INTERACTION_COLLISION_LAYER
	collision_mask = MOVEMENT_COLLISION_LAYER
	monitoring = true
	monitorable = true


func contains_body(body: PhysicsBody3D) -> bool:
	return body != null and overlaps_body(body)
