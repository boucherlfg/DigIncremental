class_name SkillTree
extends Node
## Owns which skills are bought and sells the others.

@export var catalog: SkillCatalog

var _owned: Dictionary[StringName, bool] = {}


func _ready() -> void:
	Events.skill_purchase_requested.connect(_on_purchase_requested)
	Events.payment_accepted.connect(_on_payment_accepted)
	# Deferred so that listeners added after this node still get the initial state.
	_publish_all.call_deferred()


func is_owned(id: StringName) -> bool:
	return _owned.has(id)


func is_revealed(skill: SkillData) -> bool:
	return skill.parent == &"" or is_owned(skill.parent)


func _on_purchase_requested(id: StringName) -> void:
	var skill := _find(id)
	if skill != null and is_revealed(skill) and not is_owned(id):
		Events.payment_requested.emit(id, skill.price)


func _on_payment_accepted(order_id: StringName) -> void:
	var skill := _find(order_id)
	if skill != null:
		_owned[order_id] = true
		Events.skill_changed.emit(skill, true)


func _find(id: StringName) -> SkillData:
	for skill in catalog.skills:
		if skill.id == id:
			return skill
	return null


func _publish_all() -> void:
	for skill in catalog.skills:
		Events.skill_changed.emit(skill, is_owned(skill.id))
