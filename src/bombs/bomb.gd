class_name Bomb
extends CharacterBody2D
## One thrown bomb: flies, bounces off the ground and goes off when its fuse ends.

var config: BombConfig
var blast_radius: float
var blast_damage: float

var _fuse: float


func _ready() -> void:
	# Nothing bumps into it; it only collides with the ground.
	collision_layer = 0
	var shape := CircleShape2D.new()
	shape.radius = config.size / 2
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	var sprite := Sprite2D.new()
	sprite.texture = config.sprite
	add_child(sprite)
	_fuse = config.fuse_seconds


func _physics_process(delta: float) -> void:
	velocity.y += config.gravity * delta
	var hit := move_and_collide(velocity * delta)
	if hit != null:
		velocity = velocity.bounce(hit.get_normal()) * config.bounce
	_fuse -= delta
	if _fuse <= 0.0:
		set_physics_process(false)
		Events.bomb_exploded.emit(global_position, blast_radius, blast_damage)
		queue_free()
