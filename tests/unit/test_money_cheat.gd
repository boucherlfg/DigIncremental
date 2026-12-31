extends TestCase

var _config: CheatConfig = load("res://resources/cheat_config.tres")


func _make_cheat() -> Wallet:
	var wallet: Wallet = add(Wallet.new())
	var cheat := MoneyCheat.new()
	cheat.config = _config
	add(cheat)
	return wallet


func test_five_quick_taps_give_a_thousand() -> void:
	var wallet := _make_cheat()
	for i in 4:
		Events.money_tapped.emit()
	assert_eq(wallet.money, 0, "not yet")
	Events.money_tapped.emit()
	assert_eq(wallet.money, 1000)
	for i in 5:
		Events.money_tapped.emit()
	assert_eq(wallet.money, 2000, "and again")


func test_a_pause_starts_the_count_over() -> void:
	var wallet := _make_cheat()
	for i in 4:
		Events.money_tapped.emit()
	await get_tree().create_timer(_config.max_gap_seconds + 0.2).timeout
	Events.money_tapped.emit()
	assert_eq(wallet.money, 0)


func test_clicking_the_money_in_the_menu_counts_as_a_tap() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var menu: ShopMenu = main.get_node("Hud/ShopMenu")
	menu.show()
	await get_tree().process_frame
	await get_tree().process_frame
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = menu.money.get_global_rect().get_center()
	for i in 5:
		click.pressed = true
		get_viewport().push_input(click.duplicate(), true)
		click.pressed = false
		get_viewport().push_input(click.duplicate(), true)
	assert_eq((main.get_node("Wallet") as Wallet).money, 1000)
