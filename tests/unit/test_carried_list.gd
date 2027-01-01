extends TestCase

var _config: CarriedConfig = load("res://resources/carried_config.tres")
var _dirt: BlockType = load("res://resources/blocks/dirt.tres")


func test_lists_each_block_with_its_count() -> void:
	var list := CarriedList.new()
	list.config = _config
	add(list)
	var stone := BlockType.new()
	stone.icon = _dirt.icon
	Events.inventory_changed.emit({_dirt: 3, stone: 1}, 4, 5)
	assert_eq(list.counts(), PackedStringArray(["x3", "x1"]))
	assert_eq((list.get_child(0).get_child(0) as TextureRect).texture, _dirt.icon)
	Events.inventory_changed.emit({}, 0, 5)
	assert_eq(list.counts(), PackedStringArray())


func test_money_and_blocks_are_always_at_the_top_left() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var column: CornerColumn = main.get_node("Hud/Status")
	var money: MoneyCounter = main.get_node("Hud/Status/Money")
	var list: CarriedList = main.get_node("Hud/Status/Carried")
	await physics_frames(3)
	Events.block_mined.emit(_dirt)
	Events.money_changed.emit(7)
	await get_tree().create_timer(1.0).timeout
	assert_eq(column.visible, true)
	assert_eq(column.position, Vector2.ONE * _config.margin)
	assert_eq(money.text, "$7")
	assert_eq(list.counts(), PackedStringArray(["x1"]))
	assert_eq(money.mouse_filter, Control.MOUSE_FILTER_IGNORE, "clicks pass through")


func test_the_block_being_sold_fills_from_the_bottom() -> void:
	var list := CarriedList.new()
	list.config = _config
	add(list)
	Events.inventory_changed.emit({_dirt: 2}, 2, 5)
	var size := _dirt.icon.get_size()
	Events.sale_progressed.emit(0.25)
	assert_eq(list.sale_fill(), Rect2(0, size.y * 0.75, size.x, size.y * 0.25))
	# A rebuilt list keeps the progress.
	Events.inventory_changed.emit({_dirt: 3}, 3, 5)
	assert_eq(list.sale_fill().size.y, size.y * 0.25)
	Events.sale_progressed.emit(0.0)
	assert_eq(list.sale_fill().size.y, 0.0)


func test_the_seller_reports_its_progress() -> void:
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	seller.set_process(false)
	var progress: Array[float] = []
	listen(Events.sale_progressed, func(fraction: float) -> void: progress.append(fraction))
	Events.inventory_changed.emit({_dirt: 1}, 1, 5)
	seller._process(2.5)
	assert_eq(progress.back(), 0.5)
	Events.inventory_changed.emit({}, 0, 5)
	assert_eq(progress.back(), 0.0)


func test_the_bottom_of_the_fill_stays_put_as_it_rises() -> void:
	var list := CarriedList.new()
	list.config = _config
	add(list)
	Events.inventory_changed.emit({_dirt: 1}, 1, 5)
	var bottom := _dirt.icon.get_size().y
	var moved: Array[float] = []
	var fractions := 0
	for step in 300:
		Events.sale_progressed.emit(step / 300.0)
		await get_tree().process_frame
		var fill := list.sale_fill()
		if fill.end.y != bottom:
			moved.append(step / 300.0)
		if fill.size.y != roundf(fill.size.y):
			fractions += 1
	assert_eq(moved, [] as Array[float], "bottom edge")
	assert_eq(fractions, 0, "whole pixels only")
