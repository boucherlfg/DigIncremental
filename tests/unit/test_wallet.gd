extends TestCase


func test_dug_coins_are_added() -> void:
	var wallet: Wallet = add(Wallet.new())
	Events.dug.emit(5)
	Events.dug.emit(2)
	assert_eq(wallet.coins, 7)


func test_affordable_payment_is_accepted() -> void:
	var wallet: Wallet = add(Wallet.new())
	var accepted: Array[StringName] = []
	listen(Events.payment_accepted, func(id: StringName) -> void: accepted.append(id))
	Events.dug.emit(10)
	Events.payment_requested.emit(&"order", 10)
	assert_eq(wallet.coins, 0)
	assert_eq(accepted, [&"order"] as Array[StringName])


func test_unaffordable_payment_is_ignored() -> void:
	var wallet: Wallet = add(Wallet.new())
	var accepted: Array[StringName] = []
	listen(Events.payment_accepted, func(id: StringName) -> void: accepted.append(id))
	Events.dug.emit(9)
	Events.payment_requested.emit(&"order", 10)
	assert_eq(wallet.coins, 9)
	assert_eq(accepted.size(), 0)
