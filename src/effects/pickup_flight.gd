class_name PickupFlight
extends Node2D
## Flies a collected block's picture across the screen to the carried blocks.

@export var config: EffectsConfig
@export var ui: CarriedConfig

## Where on screen each flying block started, and how long ago.
var _starts: Dictionary[Sprite2D, Vector2] = {}
var _ages: Dictionary[Sprite2D, float] = {}


func _ready() -> void:
	Events.block_collected.connect(_on_block_collected)


## Where on screen the first carried block is drawn, under the money.
func target() -> Vector2:
	var below_money := Vector2(0, ui.money_height + ui.gap)
	return Vector2.ONE * ui.margin + below_money + Vector2.ONE * ui.icon_half


func _process(delta: float) -> void:
	for block: Sprite2D in _ages.keys():
		_ages[block] += delta
		var progress := _ages[block] / config.flight_seconds
		if progress >= 1.0:
			_ages.erase(block)
			_starts.erase(block)
			block.free()
			continue
		# Starts slowly and speeds up, as if pulled in.
		block.position = _starts[block].lerp(target(), progress * progress)
		block.scale = Vector2.ONE * lerpf(1.0, config.flight_end_scale, progress)


func _on_block_collected(at: Vector2, type: BlockType) -> void:
	var block := Sprite2D.new()
	block.texture = type.icon
	# From the world to this node's screen layer.
	block.position = get_viewport().get_canvas_transform() * at
	add_child(block)
	_starts[block] = block.position
	_ages[block] = 0.0
