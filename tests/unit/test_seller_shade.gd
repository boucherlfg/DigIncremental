extends TestCase


func test_shades_the_seller_only_while_the_mouse_is_on_him() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var seller: Seller = main.get_node("SellerBody/Seller")
	var shade: SellerShade = main.get_node("SellerBody/Seller/Shade")
	await physics_frames(2)
	assert_eq(shade.visible, false)
	Events.aim_changed.emit(seller.global_position + Vector2(5, 5))
	assert_eq(shade.visible, true)
	assert_eq(shade.texture, seller.texture)
	Events.aim_changed.emit(seller.global_position + Vector2(20, 0))
	assert_eq(shade.visible, false, "beside him")
	Events.aim_changed.emit(seller.global_position)
	Events.aim_changed.emit(Vector2.INF)
	assert_eq(shade.visible, false, "mouse gone")
