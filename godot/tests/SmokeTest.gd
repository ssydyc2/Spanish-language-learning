extends SceneTree

var failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_main: PackedScene = load("res://scenes/Main.tscn")
	if packed_main == null:
		_fail("Main.tscn could not be loaded")
		quit(1)
		return

	var main := packed_main.instantiate()
	get_root().add_child(main)
	await process_frame
	await process_frame

	var village: Node = main.get("village")
	if village == null:
		_fail("3D village was not instantiated")
	else:
		_check(village.get_portals().size() == 3, "Village exposes exactly three portals")
		_check(village.get_spawn_position("Start") == Vector3(0.0, 0.05, 10.5), "Village start spawn is stable")
		_check(village.get_spawn_position("SchoolReturn") == Vector3(0.0, 0.05, -6.8), "School return spawn is stable")
		_check(village.get_spawn_position("LibraryReturn") == Vector3(-10.2, 0.05, 3.25), "Library return spawn is stable")
		_check(village.get_spawn_position("CafeReturn") == Vector3(10.2, 0.05, 3.25), "Cafe return spawn is stable")

	_check(main.get("active_mode") == "3d", "Game starts in 3D village mode")

	var return_spawns := {
		"school": "SchoolReturn",
		"library": "LibraryReturn",
		"cafe": "CafeReturn"
	}
	for location_id in ["school", "library", "cafe"]:
		main.call("_load_location", location_id, "Entry")
		await process_frame
		_check(main.get("active_mode") == "2d", "%s switches to the existing 2D mode" % location_id)
		_check(main.get("current_scene_id") == location_id, "%s scene id is preserved" % location_id)

		main.call("_load_location", "village", return_spawns[location_id])
		await process_frame
		_check(main.get("active_mode") == "3d", "Returning from %s restores 3D mode" % location_id)
		_check(main.get("current_scene_id") == "village", "Village scene id is restored after %s" % location_id)

	if failures.is_empty():
		print("HD2D smoke test passed")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_fail(label)


func _fail(label: String) -> void:
	failures.append("FAIL: " + label)
