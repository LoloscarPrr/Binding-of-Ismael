extends SceneTree

# Execute with an isolated user profile (see workflow). Use the actual entry scene,
# HUD and input chain, including the bomb button and both sticks.
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("PILOT FAIL: " + message)

func _touch(id: int, point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = point
	event.pressed = pressed
	root.push_input(event, true)

func _tap(id: int, point: Vector2) -> void:
	_touch(id, point, true)
	_touch(id, point, false)

func _run() -> void:
	root.size = Vector2i(2400,1080) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280,720)
	var scene := load("res://scenes/main.tscn") as PackedScene
	change_scene_to_packed(scene)
	for frame in range(5):
		await process_frame
		if current_scene != null:
			break
	if current_scene == null:
		printerr("PILOT FAIL: cannot load main scene")
		quit(1)
		return
	var game = current_scene
	await process_frame
	_check(paused and game._game_shell != null, "title screen")
	game._game_shell._start_or_resume()
	await process_frame
	_check(not paused and is_instance_valid(game.player), "playable player")
	_check(game.room_visual.floor_index == 1 and game.room_visual.room_kind == "inicio", "initial chamber")
	_check(game.room_visual.room_rect == game.room_rect, "room geometry")
	# Exercise a floor with a visible map even if the random mutator was Velo.
	game._floor_mutator = "normal"
	game._update_minimap()
	var map: Control = game.isaac_minimap
	var compact: Rect2 = map.get_global_rect()
	_check(map.is_visible_in_tree() and map.get("dungeon") == game._dungeon, "visible dungeon")
	_check(compact.is_equal_approx(game.minimap_touch_zone.get_global_rect()), "aligned compact hit target")
	_check(not game._minimap_expanded, "starts compact")
	var left: Vector2 = game.left_stick.get_global_rect().get_center() + Vector2(40,0)
	var right: Vector2 = game.right_stick.get_global_rect().get_center() - Vector2(0,40)
	var before: Vector2 = game.player.position
	_touch(0, left, true)
	_touch(1, right, true)
	_tap(2, compact.get_center())
	await process_frame
	var large := map.get_global_rect()
	_check(game._minimap_expanded and map.get("expanded") and large.size.x > compact.size.x, "third finger opens map")
	_check(large.is_equal_approx(game.minimap_touch_zone.get_global_rect()), "aligned expanded hit target")
	_check(game.left_stick._touch_id == 0 and game.right_stick._touch_id == 1, "both sticks retained")
	_tap(2, large.get_center())
	_check(not game._minimap_expanded and map.get_global_rect().is_equal_approx(compact), "tap map to close")
	_tap(2, compact.get_center())
	_tap(2, game.room_rect.get_center() + Vector2(-85,60))
	_check(not game._minimap_expanded and game._minimap_touch_id == -1, "outside tap closes and releases")
	for frame in range(10):
		await physics_frame
	_check(game.player.position.x > before.x and game.player.aim_input.y < 0.0, "walk and aim continue")
	_touch(0, left, false)
	_touch(1, right, false)
	_tap(0, compact.get_center())
	_check(game._minimap_expanded, "single tap opens")
	_tap(0, map.get_global_rect().get_center())
	_check(not game._minimap_expanded, "single tap closes")
	game._floor_mutator = "velo"
	game._map_reveal_active = false
	game._update_minimap()
	_check(map.get("veiled") and map.get("dungeon") == null, "Velo hides previous dungeon")
	_tap(0, compact.get_center())
	_check(game._minimap_expanded and map.get("veiled"), "Velo expands without revealing rooms")
	game._map_reveal_active = true
	game._update_minimap()
	_check(not map.get("veiled") and map.get("dungeon") == game._dungeon, "map pickup removes Velo")
	_tap(0, map.get_global_rect().get_center())
	print("PILOT VIEWPORT: ", root.get_visible_rect().size, " MAP: ", compact, " -> ", large)
	game.queue_free()
	await process_frame
	if failures == 0:
		print("PILOT PASS: %d checks" % checks)
	quit(1 if failures else 0)
