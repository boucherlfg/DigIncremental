class_name ShopConfig
extends Resource
## Static look and text of the seller's menu.

@export var panel: Texture2D
@export var margin: float
@export var sell_all_text: String
@export var close_text: String
@export var money_format: String
## Name, level, number of levels and price.
@export var skill_format: String
@export var cost_format: String
@export var maxed_text: String
@export var skill_size: Vector2
## Size of the area the tree is drawn in, and where its root goes inside it.
@export var tree_size: Vector2
@export var tree_center: Vector2
## Brightens the panel art behind each skill, to stand out from the menu.
@export var node_tint: Color
## Tint of a skill that cannot be bought right now.
@export var locked_tint: Color
@export var skill_font_size: int
@export var link_color: Color
