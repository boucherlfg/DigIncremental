class_name Player
extends CharacterBody2D
## Moves the player body in response to movement events.

@export var config: PlayerConfig

var _direction: float = 0.0


func _ready() -> void:
	position = config.spawn_position
	_add_collision()
	Events.move_requested.connect(_on_move_requested)


func _physics_process(delta: float) -> void:
	velocity.x = _direction * config.speed
	velocity.y += config.gravity * delta
	move_and_slide()
	Events.player_moved.emit(position, is_on_floor())


func _on_move_requested(direction: float) -> void:
	_direction = direction


func _add_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = config.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
