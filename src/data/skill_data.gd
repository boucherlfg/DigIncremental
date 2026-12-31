class_name SkillData
extends Resource
## Static definition of one upgrade in the skill tree.

@export var id: StringName
@export var display_name: String
## What one level adds; each system reads its own skills' units.
@export var per_level: float
## Price of each level; the number of prices is the number of levels.
@export var costs: Array[int]
## The skill that hides this one until it is bought, or empty for the root.
@export var parent: StringName
@export var parent_level: int = 1
## Where the skill sits in the drawn tree, from the root in the middle.
@export var offset: Vector2
