class_name SkillTree
extends Node
## Owns the level of each skill and sells the next one.

@export var catalog: SkillCatalog

var _levels: Dictionary[StringName, int] = {}


func _ready() -> void:
	Events.skill_purchase_requested.connect(_on_purchase_requested)
	Events.payment_accepted.connect(_on_payment_accepted)
	# Deferred so that listeners added after this node still get the initial state.
	_publish_all.call_deferred()


func level_of(id: StringName) -> int:
	return _levels.get(id, 0)


func is_revealed(skill: SkillData) -> bool:
	if skill.requires != &"" and level_of(skill.requires) == 0:
		return false
	return skill.parent == &"" or level_of(skill.parent) >= skill.parent_level


func _on_purchase_requested(id: StringName) -> void:
	var skill := _find(id)
	if skill != null and is_revealed(skill) and not skill.is_maxed(level_of(id)):
		Events.payment_requested.emit(id, skill.cost_of(level_of(id)))


func _on_payment_accepted(order_id: StringName) -> void:
	var skill := _find(order_id)
	if skill != null:
		_levels[order_id] = level_of(order_id) + 1
		Events.skill_changed.emit(skill, level_of(order_id))


func _find(id: StringName) -> SkillData:
	for skill in catalog.skills:
		if skill.id == id:
			return skill
	return null


func _publish_all() -> void:
	for skill in catalog.skills:
		Events.skill_changed.emit(skill, level_of(skill.id))
