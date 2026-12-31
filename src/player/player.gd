class_name Player
extends CharacterBody2D
## Moves the player body in response to movement events.

@export var config: PlayerConfig

var _direction: float = 0.0
var _jump_queued: bool = false


func _ready() -> void:
	position = config.spawn_position
	_add_collision()
	_add_sprite()
	Events.move_requested.connect(_on_move_requested)
	Events.jump_requested.connect(_on_jump_requested)


func _physics_process(delta: float) -> void:
	velocity.x = _direction * config.speed
	velocity.y += config.gravity * delta
	if _jump_queued and is_on_floor():
		velocity.y = -config.jump_velocity
	_jump_queued = false
	move_and_slide()
	Events.player_moved.emit(position)


func _on_move_requested(direction: float) -> void:
	_direction = direction


func _on_jump_requested() -> void:
	_jump_queued = true


func _add_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = config.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

func _add_sprite() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = config.sprite
	add_child(sprite)
