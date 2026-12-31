extends TestCase


func _make_digger() -> Digger:
	var digger := Digger.new()
	digger.config = DigConfig.new()
	digger.config.base_coins_per_dig = 2
	return add(digger)


func test_dig_request_produces_base_coins() -> void:
	_make_digger()
	var amounts: Array[int] = []
	listen(Events.dug, func(amount: int) -> void: amounts.append(amount))
	Events.dig_requested.emit()
	assert_eq(amounts, [2] as Array[int])


func test_upgrade_levels_add_bonus_without_stacking_twice() -> void:
	var digger := _make_digger()
	var upgrade := UpgradeData.new()
	upgrade.id = &"test"
	upgrade.coins_per_dig_bonus = 3
	Events.upgrade_changed.emit(upgrade, 1, 0)
	Events.upgrade_changed.emit(upgrade, 2, 0)
	assert_eq(digger.coins_per_dig(), 8)
