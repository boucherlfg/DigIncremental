extends TestCase


func _make_shop() -> UpgradeShop:
	var upgrade := UpgradeData.new()
	upgrade.id = &"test"
	upgrade.base_cost = 10
	upgrade.cost_growth = 2.0
	var shop := UpgradeShop.new()
	shop.catalog = UpgradeCatalog.new()
	shop.catalog.upgrades = [upgrade]
	return add(shop)


func test_request_asks_for_the_next_level_price() -> void:
	_make_shop()
	var costs: Array[int] = []
	listen(Events.payment_requested, func(_id: StringName, cost: int) -> void: costs.append(cost))
	Events.upgrade_requested.emit(&"test")
	Events.payment_accepted.emit(&"test")
	Events.upgrade_requested.emit(&"test")
	assert_eq(costs, [10, 20] as Array[int])


func test_accepted_payment_raises_level() -> void:
	var shop := _make_shop()
	Events.payment_accepted.emit(&"test")
	assert_eq(shop.level_of(&"test"), 1)


func test_unknown_ids_are_ignored() -> void:
	var shop := _make_shop()
	var requests: Array[int] = []
	listen(Events.payment_requested, func(_id: StringName, cost: int) -> void: requests.append(cost))
	Events.upgrade_requested.emit(&"nope")
	Events.payment_accepted.emit(&"nope")
	assert_eq(requests.size(), 0)
	assert_eq(shop.level_of(&"nope"), 0)
