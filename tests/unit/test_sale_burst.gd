extends TestCase

var _dirt: BlockType = load("res://resources/blocks/dirt.tres")
var _config: SaleBurstConfig = load("res://resources/sale_burst_config.tres")


func test_coins_burst_out_when_a_block_sells_and_then_vanish() -> void:
	var burst := SaleBurst.new()
	burst.config = _config
	add(burst)
	burst.set_process(false)
	var sold: Dictionary[BlockType, int] = {_dirt: 1}
	Events.blocks_sold.emit(sold)
	assert_eq(burst.get_child_count(), _config.count)
	burst._process(_config.seconds / 2.0)
	var coin: Sprite2D = burst.get_child(0)
	assert_eq(coin.position.length() > 0.0, true, "flying out")
	assert_eq(coin.modulate.a < 1.0, true, "fading")
	burst._process(_config.seconds)
	assert_eq(burst.get_child_count(), 0)


func test_they_come_out_of_the_carried_block() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(3)
	Events.block_mined.emit(_dirt)
	await get_tree().process_frame
	await get_tree().process_frame
	var icon: Control = main.get_node("Hud/Status/Carried").get_child(0).get_child(0)
	var burst: Node2D = main.get_node("Hud/SaleBurst")
	assert_eq(burst.position, icon.get_global_rect().get_center())
