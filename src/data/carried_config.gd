class_name CarriedConfig
extends Resource
## Static look and text of the money and carried blocks at the top left.

## Gap from the top and left edges of the screen.
@export var margin: float
## Height of the money line, and the gap under each line.
@export var money_height: float
@export var gap: int
## How many of one block are carried.
@export var count_format: String
## Half the size of a carried block's picture: where a flying one arrives.
@export var icon_half: float
## Laid over a block's picture, rising as it is sold.
@export var sale_fill: Color
## How small a clicked block's picture gets, as a part of its size.
@export var squash_scale: float
## How long it takes to spring back.
@export var squash_seconds: float
