extends TestCase

var _dirt: BlockType = load("res://resources/blocks/dirt.tres")
var _config: SaleHintConfig = load("res://resources/sale_hint_config.tres")


func test_shows_for_the_first_block_only_until_it_is_clicked() -> void:
	var hint := SaleHint.new()
	hint.config = _config
	add(hint)
	assert_eq(hint.visible, false)
	Events.block_mined.emit(_dirt)
	assert_eq(hint.visible, true)
	assert_eq((hint.get_child(1) as Label).text, _config.text)
	Events.sale_boost_requested.emit(_dirt)
	assert_eq(hint.visible, false, "clicked")
	Events.block_mined.emit(_dirt)
	assert_eq(hint.visible, false, "never again")


func test_points_at_the_carried_block_from_beside_it() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(3)
	Events.block_mined.emit(_dirt)
	await get_tree().process_frame
	await get_tree().process_frame
	var hint: Control = main.get_node("Hud/SaleHint")
	var row: Control = main.get_node("Hud/Status/Carried").get_child(0)
	var icon: Control = row.get_child(0)
	var label: Control = row.get_child(1)
	var arrow: Control = hint.get_child(0)
	assert_eq(arrow.get_global_rect().position.x >= label.get_global_rect().end.x, true, "clear of the count")
	var level := icon.get_global_rect().get_center().y - arrow.get_global_rect().get_center().y
	assert_eq(absf(level) < 4.0, true, "level with the block: %s" % level)
