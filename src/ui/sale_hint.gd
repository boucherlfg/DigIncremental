class_name SaleHint
extends HBoxContainer
## Points at the carried block the first time one is mined, until it is clicked.

@export var config: SaleHintConfig

var _seen: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = config.position
	var arrow := TextureRect.new()
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow.texture = config.arrow
	arrow.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	add_child(arrow)
	var message := Label.new()
	message.text = config.text
	add_child(message)
	hide()
	Events.block_mined.connect(_on_block_mined)
	Events.sale_boost_requested.connect(hide.unbind(1))


## Only ever for the first block.
func _on_block_mined(_block: BlockType) -> void:
	if not _seen:
		_seen = true
		show()
