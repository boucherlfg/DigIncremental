class_name BombThrower
extends Node2D
## Puts each thrown bomb into the world.

@export var config: BombConfig


func _ready() -> void:
	Events.bomb_thrown.connect(_on_bomb_thrown)


func _on_bomb_thrown(from: Vector2, direction: Vector2, radius: float, damage: float) -> void:
	var bomb := Bomb.new()
	bomb.config = config
	bomb.blast_radius = radius
	bomb.blast_damage = damage
	bomb.position = to_local(from)
	bomb.velocity = direction * config.throw_speed
	add_child(bomb)
