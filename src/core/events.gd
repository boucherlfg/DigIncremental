## Global event bus (autoload "Events"). Declares signals only: no state, no logic.
extends Node

## The player wants to move: -1 is left, 1 is right, 0 is stop.
signal move_requested(direction: float)
## The player wants to jump.
signal jump_requested
## The player is clicking or touching a point of the world to mine it.
signal mine_requested(at: Vector2)
## The pickaxe swings at a point that is within reach.
signal hit_requested(at: Vector2, radius: float)
## A swing damaged at least one tile.
signal hit_landed(at: Vector2)
## A tile's damage changed: it now carries this many hits.
signal tile_damaged(cell: Vector2i, hits: int)
## The character is at this position, standing on something or in the air.
signal player_moved(position: Vector2, on_floor: bool)
## The player wants to enter or leave full screen.
signal fullscreen_requested
## The mouse points at this spot of the world, or at Vector2.INF for nowhere.
signal aim_changed(at: Vector2)
## Which tiles would a hit here damage? A radius of 0 means none.
signal target_requested(at: Vector2, radius: float)
## The tiles that a click would damage right now.
signal cells_targeted(cells: Array[Vector2i])
## The mouse moved to this spot of the screen, or left the game (Vector2.INF).
signal pointer_moved(screen_position: Vector2)
## How recharged the pickaxe is, from 0 just after a hit to 1 when ready.
signal cooldown_changed(charge: float)
