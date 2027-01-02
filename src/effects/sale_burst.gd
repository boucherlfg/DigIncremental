class_name SaleBurst
extends Node2D
## Throws coins out of a carried block's slot as one of those blocks is sold.

@export var config: SaleBurstConfig

var _velocities: Dictionary[Sprite2D, Vector2] = {}
var _ages: Dictionary[Sprite2D, float] = {}
## The kinds listed now and before the last change: a sold kind may be gone now.
var _listed: Array = []
var _listed_before: Array = []


func _ready() -> void:
	Events.inventory_changed.connect(_on_inventory_changed)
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


func _on_inventory_changed(counts: Dictionary, _used: int, _capacity: int) -> void:
	_listed_before = _listed
	_listed = counts.keys()


func _on_blocks_sold(sold: Dictionary) -> void:
	var line := maxi(_listed_before.find(sold.keys()[0]), 0)
	var from := config.position + Vector2(0, line * config.row_pitch)
	for i in config.count:
		var coin := Sprite2D.new()
		coin.texture = config.coin
		coin.position = from
		add_child(coin)
		# All around, every other coin slower so that they do not form a ring.
		var speed := config.speed * (1.0 if i % 2 == 0 else 0.6)
		_velocities[coin] = Vector2.from_angle(TAU * i / config.count) * speed
		_ages[coin] = 0.0
