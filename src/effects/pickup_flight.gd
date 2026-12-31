class_name PickupFlight
extends Node2D
## Flies a broken block's picture across the screen to the inventory button.

@export var config: EffectsConfig
@export var ui: InventoryUiConfig

## Where on screen each flying block started, and how long ago.
var _starts: Dictionary[Sprite2D, Vector2] = {}
var _ages: Dictionary[Sprite2D, float] = {}


func _ready() -> void:
	Events.tile_broken.connect(_on_tile_broken)


## The centre of the inventory button, on screen.
func target() -> Vector2:
	return Vector2.ONE * ui.margin + ui.button.get_size() / 2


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


func _on_tile_broken(at: Vector2, type: BlockType) -> void:
	var block := Sprite2D.new()
	block.texture = type.icon
	# From the world to this node's screen layer.
	block.position = get_viewport().get_canvas_transform() * at
	add_child(block)
	_starts[block] = block.position
	_ages[block] = 0.0
