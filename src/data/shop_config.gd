class_name ShopConfig
extends Resource
## Static look and text of the seller's menu.

## Opaque art that fills the menu.
@export var background: Texture2D
@export var margin: float
@export var close_text: String
@export var money_format: String
## Name and price.
@export var skill_format: String
@export var cost_format: String
@export var owned_text: String
@export var skill_size: Vector2
## How much farther from the root a skill is than its parent, at least.
@export var tree_link: float
## Space kept clear between two skills.
@export var tree_gap: float
## How much wider than tall the tree spreads, to suit the screen.
@export var tree_stretch: float
## How the circle is shared between branches: 1 gives each a slice as wide as its
## number of tips, and less gives small branches more room beside large ones.
@export var tree_evenness: float
## How much farther out a skill goes for each skill it leads to.
@export var tree_hub: float
## How many starting angles are tried to find the tidiest tree.
@export var tree_turns: int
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
## The usual font, which can also write the coin that stands for money.
@export var coin_font: Font
