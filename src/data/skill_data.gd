class_name SkillData
extends Resource
## Static definition of one upgrade in the skill tree.

@export var id: StringName
@export var display_name: String
## An improvement that several skills add up to, or empty when it is the id.
@export var effect: StringName
## What one level adds; each system reads its own skills' units.
@export var per_level: float
## Price of each level; the number of prices is the number of levels.
@export var costs: Array[int]
## The skill that hides this one until it is bought, or empty for the root.
@export var parent: StringName
@export var parent_level: int = 1
## A second skill that must be bought before this one shows, or empty for none.
@export var requires: StringName
## On the path to new kinds of upgrade: drawn bigger, with a gold border.
@export var milestone: bool


func effect_name() -> StringName:
	return id if effect == &"" else effect


func is_maxed(level: int) -> bool:
	return level >= costs.size()


## The price of the level after this one. Not for a maxed skill.
func cost_of(level: int) -> int:
	return costs[mini(level, costs.size() - 1)]
