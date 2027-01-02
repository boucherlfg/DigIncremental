class_name DebrisBurst
extends Node2D
## Throws bits of blocks: chunks as one breaks, small chips as it is struck.

@export var config: EffectsConfig

var _velocities: Dictionary[Sprite2D, Vector2] = {}
var _ages: Dictionary[Sprite2D, float] = {}
var _lifetimes: Dictionary[Sprite2D, float] = {}


func _ready() -> void:
	Events.tile_broken.connect(_on_tile_broken)
	Events.tile_chipped.connect(_on_tile_chipped)


func _process(delta: float) -> void:
	for chunk: Sprite2D in _ages.keys():
		_ages[chunk] += delta
		if _ages[chunk] >= _lifetimes[chunk]:
			_ages.erase(chunk)
			_lifetimes.erase(chunk)
			_velocities.erase(chunk)
			chunk.free()
			continue
		_velocities[chunk] += Vector2.DOWN * config.debris_gravity * delta
		chunk.position += _velocities[chunk] * delta
		chunk.modulate.a = 1.0 - _ages[chunk] / _lifetimes[chunk]


func _on_tile_broken(at: Vector2, block: BlockType) -> void:
	for i in config.debris_count:
		# Spread all around, every other chunk slower so that they do not form a ring.
		var speed := config.debris_speed * (1.0 if i % 2 == 0 else 0.6)
		_throw(at, block, Vector2.from_angle(TAU * i / config.debris_count) * speed,
				config.debris_seconds)


func _on_tile_chipped(at: Vector2, block: BlockType) -> void:
	for i in config.chip_count:
		# Fanned over the top half, so that they spray up off the ground.
		var direction := Vector2.from_angle(-PI * (i + 0.5) / config.chip_count)
		_throw(at, block, direction * config.chip_speed, config.chip_seconds).scale = \
				Vector2.ONE * config.chip_scale


func _throw(at: Vector2, block: BlockType, velocity: Vector2, seconds: float) -> Sprite2D:
	var chunk := Sprite2D.new()
	chunk.texture = block.debris_texture
	chunk.position = to_local(at)
	add_child(chunk)
	_velocities[chunk] = velocity
	_ages[chunk] = 0.0
	_lifetimes[chunk] = seconds
	return chunk
