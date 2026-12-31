class_name HitFlash
extends Sprite2D
## Briefly shows the circle where a hit landed.

@export var config: MiningConfig

var _time_left: float = 0.0


func _ready() -> void:
	texture = config.hit_texture
	scale = Vector2.ONE * config.hit_diameter / texture.get_width()
	hide()
	Events.hit_landed.connect(_on_hit_landed)
	Events.skill_changed.connect(_on_skill_changed)


func _process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		hide()


func _on_hit_landed(at: Vector2) -> void:
	position = at
	_time_left = config.flash_seconds
	show()


func _on_skill_changed(skill: SkillData, level: int) -> void:
	if skill.id == &"radius":
		var diameter := maxf(config.hit_diameter, 2.0 * skill.per_level * level)
		scale = Vector2.ONE * diameter / texture.get_width()
