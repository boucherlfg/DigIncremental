class_name FallingBody
extends CharacterBody2D
## Starts on the floor in the middle of the level and falls when nothing is under it.

@export var config: SellerConfig
@export var level: LevelConfig


func _ready() -> void:
	# Nothing bumps into it; it only collides with the ground.
	collision_layer = 0
	var shape := RectangleShape2D.new()
	shape.size = config.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	var floor_rect := level.floor_rect()
	position = Vector2(floor_rect.get_center().x, floor_rect.position.y - config.size.y / 2)


func _physics_process(delta: float) -> void:
	velocity.y += config.gravity * delta
	move_and_slide()
