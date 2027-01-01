class_name ShopConfig
extends Resource
## Static look and text of the seller's menu.

## Opaque art that fills the menu.
@export var background: Texture2D
@export var margin: float
@export var close_text: String
@export var money_format: String
## Name, level, number of levels and price.
@export var skill_format: String
## Name, level and price, for a skill whose levels never end.
@export var endless_skill_format: String
@export var cost_format: String
@export var maxed_text: String
@export var skill_size: Vector2
## Size of the area the tree is drawn in.
@export var tree_size: Vector2
## Distance from the root for each step down the tree, across and down.
@export var tree_step: Vector2
## Where the first branch's slice of the circle begins, in degrees, 0 being right.
@export var tree_start_angle: float
## Art behind each skill: fully opaque, so that nothing shows through.
@export var node: Texture2D
## Tint of a skill that cannot be bought right now.
@export var locked_tint: Color
@export var skill_font_size: int
@export var link_color: Color
## Smallest size of the close button, big enough for a thumb.
@export var button_size: Vector2
## How quickly the money runs to its new amount; higher is faster.
@export var money_speed: float
@export var min_zoom: float
@export var max_zoom: float
## How much one notch of the mouse wheel zooms.
@export var zoom_step: float
## How far a pointer moves before it drags instead of clicking.
@export var drag_threshold: float
## Art and size of a milestone, larger than the other skills.
@export var milestone_node: Texture2D
@export var milestone_size: Vector2
