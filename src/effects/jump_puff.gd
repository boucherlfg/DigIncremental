class_name JumpPuff
extends Node2D
## Puffs a little cloud where the character jumps off thin air.

@export var config: PuffConfig

var _ages: Dictionary[Sprite2D, float] = {}


func _ready() -> void:
	Events.air_jumped.connect(_on_air_jumped)


func _process(delta: float) -> void:
	for cloud: Sprite2D in _ages.keys():
		_ages[cloud] += delta
		var progress := _ages[cloud] / config.seconds
		if progress >= 1.0:
			_ages.erase(cloud)
			cloud.free()
			continue
		cloud.scale = Vector2.ONE * lerpf(1.0, config.end_scale, progress)
		cloud.modulate.a = 1.0 - progress


func _on_air_jumped(feet: Vector2) -> void:
	var cloud := Sprite2D.new()
	cloud.texture = config.texture
	cloud.position = to_local(feet)
	add_child(cloud)
	_ages[cloud] = 0.0
