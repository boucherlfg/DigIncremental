class_name DebrisBurst
extends Node2D
## Throws chunks of a block out of its tile as it breaks.

@export var config: EffectsConfig

var _velocities: Dictionary[Sprite2D, Vector2] = {}
var _ages: Dictionary[Sprite2D, float] = {}


func _ready() -> void:
	Events.tile_broken.connect(_on_tile_broken)


func _process(delta: float) -> void:
	for chunk: Sprite2D in _ages.keys():
		_ages[chunk] += delta
		if _ages[chunk] >= config.debris_seconds:
			_ages.erase(chunk)
			_velocities.erase(chunk)
			chunk.free()
			continue
		_velocities[chunk] += Vector2.DOWN * config.debris_gravity * delta
		chunk.position += _velocities[chunk] * delta
		chunk.modulate.a = 1.0 - _ages[chunk] / config.debris_seconds


func _on_tile_broken(at: Vector2, block: BlockType) -> void:
	for i in config.debris_count:
		var chunk := Sprite2D.new()
		chunk.texture = block.debris_texture
		chunk.position = to_local(at)
		add_child(chunk)
		# Spread all around, every other chunk slower so that they do not form a ring.
		var speed := config.debris_speed * (1.0 if i % 2 == 0 else 0.6)
		_velocities[chunk] = Vector2.from_angle(TAU * i / config.debris_count) * speed
		_ages[chunk] = 0.0
