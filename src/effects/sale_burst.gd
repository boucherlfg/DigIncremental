class_name SaleBurst
extends Node2D
## Throws coins out of the carried block's slot as a block is sold.

@export var config: SaleBurstConfig

var _velocities: Dictionary[Sprite2D, Vector2] = {}
var _ages: Dictionary[Sprite2D, float] = {}


func _ready() -> void:
	position = config.position
	Events.blocks_sold.connect(_on_blocks_sold)


func _process(delta: float) -> void:
	for coin: Sprite2D in _ages.keys():
		_ages[coin] += delta
		if _ages[coin] >= config.seconds:
			_ages.erase(coin)
			_velocities.erase(coin)
			coin.free()
			continue
		_velocities[coin] += Vector2.DOWN * config.gravity * delta
		coin.position += _velocities[coin] * delta
		coin.modulate.a = 1.0 - _ages[coin] / config.seconds


func _on_blocks_sold(_sold: Dictionary) -> void:
	for i in config.count:
		var coin := Sprite2D.new()
		coin.texture = config.coin
		add_child(coin)
		# All around, every other coin slower so that they do not form a ring.
		var speed := config.speed * (1.0 if i % 2 == 0 else 0.6)
		_velocities[coin] = Vector2.from_angle(TAU * i / config.count) * speed
		_ages[coin] = 0.0
