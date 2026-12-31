extends TestCase

var _config: ShopConfig = load("res://resources/shop_config.tres")


func _make_menu() -> ShopMenu:
	var menu := ShopMenu.new()
	menu.config = _config
	add(menu)
	menu.show()
	return menu


func test_covers_the_whole_screen_with_an_x_at_the_top_right() -> void:
	var menu := _make_menu()
	await get_tree().process_frame
	await get_tree().process_frame
	var screen := get_viewport().get_visible_rect()
	assert_eq(menu.get_global_rect(), screen)
	var close := menu.close_button.get_global_rect()
	assert_eq(menu.close_button.text, "X")
	assert_eq(close.end.x > screen.end.x - 20 and close.position.y < 20, true, str(close))


func test_sell_all_is_grayed_out_with_nothing_to_sell() -> void:
	var menu := _make_menu()
	Events.inventory_changed.emit({}, 0, 5)
	assert_eq(menu.sell_button.disabled, true)
	assert_eq(menu.sell_button.modulate, _config.locked_tint)
	Events.inventory_changed.emit({}, 2, 5)
	assert_eq(menu.sell_button.disabled, false)
	assert_eq(menu.sell_button.modulate, Color.WHITE)


func test_the_money_runs_up_to_its_new_amount() -> void:
	var menu := _make_menu()
	menu.money.set_process(false)
	Events.money_changed.emit(100)
	menu.money._process(0.05)
	var early := int(menu.money.text.trim_prefix("$"))
	assert_eq(early > 0 and early < 100, true, menu.money.text)
	menu.money._process(0.05)
	assert_eq(int(menu.money.text.trim_prefix("$")) > early, true, "rising")
	for i in 100:
		menu.money._process(0.05)
	assert_eq(menu.money.text, "$100")


func _push(event: InputEvent) -> void:
	get_viewport().push_input(event, true)


func _mouse(button: MouseButton, at: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.position = at
	event.pressed = pressed
	_push(event)


func _touch(finger: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = pressed
	_push(event)


func _finger_moves(finger: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = at
	_push(event)


func test_dragging_moves_the_tree() -> void:
	var menu := _make_menu()
	await get_tree().process_frame
	var start := menu.tree.position
	_mouse(MOUSE_BUTTON_LEFT, Vector2(100, 100), true)
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(150, 130)
	_push(motion)
	_mouse(MOUSE_BUTTON_LEFT, Vector2(150, 130), false)
	assert_eq(menu.tree.position, start + Vector2(50, 30))


func test_the_wheel_zooms_within_limits_about_the_pointer() -> void:
	var menu := _make_menu()
	await get_tree().process_frame
	var at := Vector2(200, 150)
	var under := menu.tree.get_global_transform().affine_inverse() * at
	_mouse(MOUSE_BUTTON_WHEEL_UP, at, true)
	assert_eq(menu.view.zoom, _config.zoom_step)
	assert_eq((menu.tree.get_global_transform() * under).distance_to(at) < 0.1, true, "stays put")
	for i in 30:
		_mouse(MOUSE_BUTTON_WHEEL_UP, at, true)
	assert_eq(menu.view.zoom, _config.max_zoom)
	for i in 30:
		_mouse(MOUSE_BUTTON_WHEEL_DOWN, at, true)
	assert_eq(menu.view.zoom, _config.min_zoom)


func test_pinching_zooms() -> void:
	var menu := _make_menu()
	await get_tree().process_frame
	_touch(0, Vector2(100, 100), true)
	_touch(1, Vector2(200, 100), true)
	_finger_moves(1, Vector2(250, 100))
	assert_eq(is_equal_approx(menu.view.zoom, 1.5), true, str(menu.view.zoom))


func test_a_drag_does_not_buy_the_skill_under_it() -> void:
	var menu := _make_menu()
	Events.skill_changed.emit(load("res://resources/skills/damage.tres"), 0)
	var requests: Array[StringName] = []
	listen(Events.skill_purchase_requested, func(id: StringName) -> void: requests.append(id))
	var button := menu.tree.button_for(&"damage")
	Events.tree_pressed.emit()
	Events.tree_dragged.emit()
	button.pressed.emit()
	assert_eq(requests.size(), 0, "dragged")
	Events.tree_pressed.emit()
	button.pressed.emit()
	assert_eq(requests, [&"damage"] as Array[StringName])


func test_the_touch_controls_are_off_while_it_is_open() -> void:
	var controls: TouchControls = add(TouchControls.new())
	var menu := _make_menu()
	assert_eq(controls.process_mode, Node.PROCESS_MODE_DISABLED)
	assert_eq(controls.visible, false)
	menu.close_button.pressed.emit()
	assert_eq(controls.process_mode, Node.PROCESS_MODE_INHERIT)
