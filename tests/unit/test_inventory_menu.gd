extends TestCase


func _make_menu() -> InventoryMenu:
	var menu := InventoryMenu.new()
	menu.config = load("res://resources/inventory_ui_config.tres")
	add(menu)
	return menu


func test_opens_and_closes_from_the_button() -> void:
	var menu := _make_menu()
	var button := InventoryButton.new()
	button.config = menu.config
	add(button)
	assert_eq(menu.visible, false)
	button.pressed.emit()
	assert_eq(menu.visible, true)
	button.pressed.emit()
	assert_eq(menu.visible, false)
	assert_eq(button.focus_mode, Control.FOCUS_NONE)


func test_lists_each_block_with_its_count_and_the_money() -> void:
	var menu := _make_menu()
	var dirt: BlockType = load("res://resources/blocks/dirt.tres")
	var stone := BlockType.new()
	stone.display_name = "Stone"
	Events.inventory_changed.emit({dirt: 3, stone: 1}, 4, 5)
	Events.money_changed.emit(12)
	assert_eq(menu.lines(), PackedStringArray(["Inventory 4/5", "Dirt x3", "Stone x1", "$12"]))
	Events.inventory_changed.emit({}, 0, 5)
	assert_eq(menu.lines(), PackedStringArray(["Inventory 0/5", "$12"]))
