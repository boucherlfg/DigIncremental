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
	assert_eq(money.text, "\uE0007")
	assert_eq(list.counts(), PackedStringArray(["x1"]))
	assert_eq(money.mouse_filter, Control.MOUSE_FILTER_IGNORE, "clicks pass through")


func test_the_block_being_sold_fills_from_the_bottom() -> void:
	var list := CarriedList.new()
	list.config = _config
	add(list)
	Events.inventory_changed.emit({_dirt: 2}, 2, 5)
	var size := _dirt.icon.get_size()
	Events.sale_progressed.emit(_dirt, 0.25)
	assert_eq(list.sale_fill(), Rect2(0, size.y * 0.75, size.x, size.y * 0.25))
	# A rebuilt list keeps the progress.
	Events.inventory_changed.emit({_dirt: 3}, 3, 5)
	assert_eq(list.sale_fill().size.y, size.y * 0.25)
	Events.sale_progressed.emit(_dirt, 0.0)
	assert_eq(list.sale_fill().size.y, 0.0)


func test_the_seller_reports_its_progress() -> void:
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	seller.set_process(false)
	Events.skill_changed.emit(load("res://resources/skills/auto_sell.tres"), true)
	var progress: Array[float] = []
	listen(Events.sale_progressed, func(_block: BlockType, fraction: float) -> void: progress.append(fraction))
	Events.inventory_changed.emit({_dirt: 1}, 1, 5)
	seller._process(5.0)
	assert_eq(progress.back(), 0.5)
	# Running out forgets the progress: the next one starts over.
	Events.inventory_changed.emit({}, 0, 5)
	Events.inventory_changed.emit({_dirt: 1}, 1, 5)
	seller._process(1.0)
	assert_eq(progress.back(), 0.1)


func test_the_bottom_of_the_fill_stays_put_as_it_rises() -> void:
	var list := CarriedList.new()
	list.config = _config
	add(list)
	Events.inventory_changed.emit({_dirt: 1}, 1, 5)
	var bottom := _dirt.icon.get_size().y
	var moved: Array[float] = []
	var fractions := 0
	for step in 300:
		Events.sale_progressed.emit(_dirt, step / 300.0)
		await get_tree().process_frame
		var fill := list.sale_fill()
		if fill.end.y != bottom:
			moved.append(step / 300.0)
		if fill.size.y != roundf(fill.size.y):
			fractions += 1
	assert_eq(moved, [] as Array[float], "bottom edge")
	assert_eq(fractions, 0, "whole pixels only")


func test_clicking_or_tapping_the_block_being_sold_hurries_it_without_mining() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var list: CarriedList = main.get_node("Hud/Status/Carried")
	await physics_frames(3)
	Events.block_mined.emit(_dirt)
	var icon: Control = list.get_child(0).get_child(0)
	assert_eq(icon.mouse_filter, Control.MOUSE_FILTER_STOP, "takes the click from the ground")
	var boosts: Array[BlockType] = []
	listen(Events.sale_boost_requested, func(block: BlockType) -> void: boosts.append(block))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	icon.gui_input.emit(click)
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	icon.gui_input.emit(tap)
	click.device = InputEvent.DEVICE_ID_EMULATION
	icon.gui_input.emit(click)
	assert_eq(boosts.size(), 2, "the finger's own click is not counted again")


func test_every_line_takes_clicks_and_shows_its_own_fill() -> void:
	var list := CarriedList.new()
	list.config = _config
	add(list)
	var stone: BlockType = load("res://resources/blocks/stone.tres")
	Events.inventory_changed.emit({_dirt: 1, stone: 1}, 2, 5)
	var size := stone.icon.get_size()
	Events.sale_progressed.emit(stone, 0.5)
	assert_eq(list.sale_fill(1).size.y, size.y * 0.5)
	assert_eq(list.sale_fill(0).size.y, 0.0)
	var boosts: Array[BlockType] = []
	listen(Events.sale_boost_requested, func(block: BlockType) -> void: boosts.append(block))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var icon: Control = list.get_child(1).get_child(0)
	assert_eq(icon.mouse_filter, Control.MOUSE_FILTER_STOP)
	icon.gui_input.emit(click)
	assert_eq(boosts, [stone] as Array[BlockType])


func test_a_clicked_block_shrinks_and_springs_back() -> void:
	var list := CarriedList.new()
	list.config = _config
	add(list)
	list.set_process(false)
	var stone: BlockType = load("res://resources/blocks/stone.tres")
	Events.inventory_changed.emit({_dirt: 1, stone: 2}, 3, 5)
	Events.sale_boost_requested.emit(stone)
	assert_eq(is_equal_approx(list.squash_of(1), _config.squash_scale), true, "shrunk")
	assert_eq(list.squash_of(0), 1.0, "only the one clicked")
	list._process(_config.squash_seconds / 2.0)
	assert_eq(list.squash_of(1) > _config.squash_scale and list.squash_of(1) < 1.0, true, "springing back")
	# A rebuilt list keeps it going.
	Events.inventory_changed.emit({_dirt: 1, stone: 1}, 2, 5)
	assert_eq(list.squash_of(1) < 1.0, true)
	list._process(_config.squash_seconds)
	assert_eq(list.squash_of(1), 1.0)
