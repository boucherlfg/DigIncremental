extends TestCase
## End to end: the shipped scene wires input, economy, shop and UI together.


func test_dig_buy_and_dig_again() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await get_tree().process_frame

	var dig: Button = main.get_node("Center/Column/DigButton")
	var label: Label = main.get_node("Center/Column/CoinLabel")
	var list: UpgradeList = main.get_node("Center/Column/UpgradeList")
	assert_eq(label.text, "Coins: 0")

	for i in 10:
		dig.pressed.emit()
	assert_eq(label.text, "Coins: 10")

	list.button_for(&"shovel").pressed.emit()
	assert_eq(label.text, "Coins: 0")
	assert_eq(list.button_for(&"shovel").text, "Better shovel (lvl 1): 15 coins")

	dig.pressed.emit()
	assert_eq(label.text, "Coins: 2")
