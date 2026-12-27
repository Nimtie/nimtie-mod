extends TurnEndTriggerStatusData

func register_callbacks(helper: CallbackHelper) -> void :
	helper.add_callback(Callbacks.TILE_BOARD_TURN_END.HARM, 
		trigger_turn_end_effect, Callbacks.BASE_GAME_PRIORITY.FIRST)


func trigger_tiles(_tile_board: TileBoard, tiles: Array[Tile]) -> void:
	var damage_tiles: Array[Tile]
	var all_tiles = _tile_board.get_tiles()
	var num_columns = _tile_board.num_columns
	var num_rows = _tile_board.num_rows
	var good_tile: Tile
	
	all_tiles.shuffle()
	for travel_tile in tiles:
		for tile in all_tiles:
			var tile_coord = tile.get_coord()
			if travel_tile.get_coord().x / (num_columns - 1) == 1 or travel_tile.get_coord().y / (num_rows - 1) == 1:
				if !tile.has_status(NimtieMod.STATUSES.TRAVEL) and tile_coord.x / (num_columns - 1) != 1 and tile_coord.y / (num_rows - 1) != 1:
					good_tile = tile
			else:
				if !tile.has_status(NimtieMod.STATUSES.TRAVEL) and (tile_coord.x / (num_columns - 1) == 1 or tile_coord.y / (num_rows - 1) == 1):
					good_tile = tile
				
				
		if [good_tile].is_empty():
			damage_tiles.append(travel_tile)
			continue
		
		var new_tile: Tile = good_tile
		new_tile.copy_tile(travel_tile)
		new_tile.add_status(NimtieMod.STATUSES.TRAVEL)
		damage_tiles.append(new_tile)

	await _tile_board.wait_for_idle()
	await trigger_tiles_harm(damage_tiles, Sounds.TILE.BLEED)
