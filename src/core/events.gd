## Global event bus (autoload "Events"). Declares signals only: no state, no logic.
extends Node

## The player wants to move: -1 is left, 1 is right, 0 is stop.
signal move_requested(direction: float)
## The player wants to jump.
signal jump_requested
## The player is clicking or touching a point of the world to mine it.
signal mine_requested(at: Vector2)
## The pickaxe swings at a point that is within reach.
signal hit_requested(at: Vector2, damage: float)
## A swing damaged a tile, at this point of it.
signal hit_landed(at: Vector2)
## How much of a tile is broken now, from 0 to 1.
signal tile_damaged(cell: Vector2i, damage: float)
## The character is at this position, standing on something or in the air.
signal player_moved(position: Vector2, on_floor: bool)
## The player wants to enter or leave full screen.
signal fullscreen_requested
## The mouse points at this spot of the world, or at Vector2.INF for nowhere.
signal aim_changed(at: Vector2)
## Which tiles would a swing at this point damage? Vector2.INF means none.
signal target_requested(at: Vector2)
## The tiles that a click would damage right now.
signal cells_targeted(cells: Array[Vector2i])
## The first stage of casting a ray: solid things shorten it.
signal ray_obstructed(ray: AimRay)
## The second stage: things that react to clicks claim it.
signal ray_probed(ray: AimRay)
## A tile broke and dropped a block of this kind.
signal block_mined(block: BlockType)
## The carried blocks: counts by BlockType, and how full that makes the inventory.
signal inventory_changed(counts: Dictionary, used: int, capacity: int)
## One carried block of this kind should be sold.
signal sell_requested(block: BlockType)
## These blocks were handed over: counts by BlockType.
signal blocks_sold(sold: Dictionary)
signal money_changed(money: int)
## The tile centred at this point broke.
signal tile_broken(at: Vector2, block: BlockType)
## The player clicked the seller from within reach.
signal shop_open_requested
## The character is too far from the seller to trade.
signal shop_close_requested
## The player wants to buy a skill.
signal skill_purchase_requested(id: StringName)
## Whether a skill has been bought.
signal skill_changed(skill: SkillData, owned: bool)
## Someone wants to spend money.
signal payment_requested(order_id: StringName, cost: int)
## The money for an order was taken.
signal payment_accepted(order_id: StringName)
## A swing at this point was turned down because the inventory is full.
signal mine_refused(at: Vector2)
## The tiles that swing would have damaged.
signal cells_refused(cells: Array[Vector2i])
## The seller's menu was opened or closed.
signal shop_visibility_changed(open: bool)
## A pointer went down on the skill tree, and may drag it.
signal tree_pressed
## That pointer is dragging, so its release is not a click.
signal tree_dragged
## The money shown in the seller's menu was clicked or tapped.
signal money_tapped
## Money is given for free.
signal money_granted(amount: int)
## The character has this many jumps unused, out of this many.
signal jumps_changed(left: int, total: int)
## How far along the sale of a block of this kind is, from 0 to 1.
signal sale_progressed(block: BlockType, fraction: float)
## The character jumped again in the air, with its feet at this point.
signal air_jumped(feet: Vector2)
## The player clicked a carried block, to hurry its sale along.
signal sale_boost_requested(block: BlockType)
## The player wants to throw a bomb at this point, or Vector2.INF for the way last aimed.
signal bomb_throw_requested(at: Vector2)
## A bomb leaves this point, to do this much harm within this many pixels.
signal bomb_thrown(from: Vector2, direction: Vector2, radius: float, damage: float)
## A bomb went off here.
signal bomb_exploded(at: Vector2, radius: float, damage: float)
## A swing struck this block at this point, and it is still standing.
signal tile_chipped(at: Vector2, block: BlockType)
## This many bombs are ready, out of this many.
signal bombs_changed(ready: int, total: int)
## A broken tile's block, centred at this point, found room in the inventory.
signal block_collected(at: Vector2, block: BlockType)
