class_name SkillData
extends Resource
## Static definition of one upgrade in the skill tree, bought once.

@export var id: StringName
@export var display_name: String
## An improvement that several skills add up to, or empty when it is the id.
@export var effect: StringName
## What it adds; each system reads its own skills' units.
@export var amount: float
@export var price: int
## The skill that hides this one until it is bought, or empty for the root.
@export var parent: StringName
## On the path to new kinds of upgrade: drawn bigger, with a gold border.
@export var milestone: bool


func effect_name() -> StringName:
	return id if effect == &"" else effect
