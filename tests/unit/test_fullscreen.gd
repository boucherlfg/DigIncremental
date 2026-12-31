extends TestCase


func _make_button(screen: SubViewport) -> FullscreenButton:
	var button := FullscreenButton.new()
	button.config = load("res://resources/screen_config.tres")
	screen.add_child(button)
	return button


func test_button_stays_in_the_top_right_corner() -> void:
	var screen: SubViewport = add(SubViewport.new())
	screen.size = Vector2i(640, 360)
	var button := _make_button(screen)
	for size: Vector2i in [Vector2i(640, 360), Vector2i(900, 500)]:
		screen.size = size
		await get_tree().process_frame
		assert_eq(button.get_rect(), Rect2(size.x - 40, 8, 32, 32), str(size))


func test_button_asks_for_full_screen_and_ignores_the_keyboard() -> void:
	var screen: SubViewport = add(SubViewport.new())
	var button := _make_button(screen)
	var requests: Array[bool] = []
	listen(Events.fullscreen_requested, func() -> void: requests.append(true))
	button.pressed.emit()
	assert_eq(requests.size(), 1)
	assert_eq(button.focus_mode, Control.FOCUS_NONE)


func test_toggle_switches_both_ways() -> void:
	var windowed := DisplayServer.WINDOW_MODE_WINDOWED
	var full := DisplayServer.WINDOW_MODE_FULLSCREEN
	assert_eq(FullscreenToggle.next_mode(windowed), full)
	assert_eq(FullscreenToggle.next_mode(full), windowed)


func test_other_screen_shapes_show_more_of_the_world() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/aspect"), "expand")
