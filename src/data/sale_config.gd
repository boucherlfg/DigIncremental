class_name SaleConfig
extends Resource
## Static numbers for selling.

## Time it takes to sell one block.
@export var seconds_per_block: float
## However many upgrades, selling a block never takes less than this.
@export var min_seconds: float
## Time one click on the block takes off the sale under way.
@export var click_seconds: float
