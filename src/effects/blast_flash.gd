class_name BlastFlash
extends Node2D
## A burst of fire as wide as the blast, fading where a bomb went off.

@export var config: BombConfig

var _ages: Dictionary[Sprite2D, float] = {}


func _ready() -> void:
	Events.bomb_exploded.connect(_on_bomb_exploded)


func _process(delta: float) -> void:
	for flash: Sprite2D in _ages.keys():
		_ages[flash] += delta
		if _ages[flash] >= config.blast_seconds:
			_ages.erase(flash)
			flash.free()
			continue
		flash.modulate.a = 1.0 - _ages[flash] / config.blast_seconds


func _on_bomb_exploded(at: Vector2, radius: float, _damage: float) -> void:
	var flash := Sprite2D.new()
	flash.texture = config.blast
	flash.position = to_local(at)
	flash.scale = Vector2.ONE * radius * 2.0 / config.blast.get_width()
	add_child(flash)
	_ages[flash] = 0.0
