class_name SkillData
extends Resource
## Static definition of one upgrade in the skill tree.

@export var id: StringName
@export var display_name: String
## What one level adds; each system reads its own skills' units.
@export var per_level: float
## Price of each level; the number of prices is the number of levels, unless endless.
@export var costs: Array[int]
## Above 1, the levels never end: each one past the listed prices costs this many
## times the one before.
@export var endless_growth: float
## The skill that hides this one until it is bought, or empty for the root.
@export var parent: StringName
@export var parent_level: int = 1
## A second skill that must be bought before this one shows, or empty for none.
@export var requires: StringName
## On the path to new kinds of upgrade: drawn bigger, with a gold border.
@export var milestone: bool


func is_endless() -> bool:
	return endless_growth > 1.0


func is_maxed(level: int) -> bool:
	return not is_endless() and level >= costs.size()


## The price of the level after this one. Not for a maxed skill.
func cost_of(level: int) -> int:
	if level < costs.size():
		return costs[level]
	return roundi(costs[-1] * pow(endless_growth, level - costs.size() + 1))
