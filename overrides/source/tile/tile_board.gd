extends "res://source/tile/tile_board.gd"

var dooming_rows = []
var is_expanding
var destroyed_battle_end = [TileStatus.ETERNAL, TileStatus.VIRUS]

#var deflation_sound = load("res://mods/nimtie_mod/sounds/balloon_deflate.wav")
var CoordTarget = load("res://source/effects/coord_target.tscn")	
	
func turn_end(reroll: = false, end_of_battle: = false):
	await super(reroll, end_of_battle)
	
	if Game.player.id == "nimtie_mod:nimtie" and Game.enemy.get_unit_name() != "Nobody":
		var targets = Game.tile_board.get_targeted_coords()
		if targets.size() > 0:
			for target in targets:
				target.clear()
			
		if !(Game.enemy.get_unit_name() == "Receiver" and Game.enemy.next_move == "bash"):
			await Game.tile_board.set_size(4,4, null, null, false, 1.0, TileBoard.ExpandMode.TOP_RIGHT)
		
		for target in targets:
			var coord = Game.tile_board.get_status_coord(target)
			var coord_target = CoordTarget.instantiate()
			Game.tile_board.set_coord_status(coord, coord_target)

		Game.enemy.dooming_columns.clear()
		Game.tile_board.dooming_rows.clear()

func calculate_crit_bonus(word_lists: Array[WordList]) -> float:
	var player_crit_chance: Dictionary = Game.player.get_crit_chance()
	if player_crit_chance.BONUS_PER_LETTER <= 0.0:
		return 0.0

	var total_crit_bonus: = 0.0

	for word_list in word_lists:
		var bonus_length = (word_list.maximum_length - player_crit_chance.MINIMUM_WORD_LENGTH)
		var crit_bonus: float = bonus_length * player_crit_chance.BONUS_PER_LETTER
		crit_bonus = maxf(0.0, crit_bonus)
		total_crit_bonus += crit_bonus
	
	if Game.player.id == "nimtie_mod:nimtie":
		total_crit_bonus *= (1.0/3.0)
		
	return total_crit_bonus
	
func get_doomed_rows() -> Array[int]:
	var doomed_rows: Array[int] = []
	_posmod_array(dooming_rows, num_rows)
	for row in dooming_rows:
		if row not in doomed_rows:
			doomed_rows.append(row)
	
	return doomed_rows
	
func get_doomed_columns() -> Array[int]:
	var doomed_columns: Array[int] = []
	if Game.main.is_battle and Game.main.enemy != null and not Game.enemy.is_defeated:
		var dooming_columns = Game.enemy.dooming_columns.duplicate()
		_posmod_array(dooming_columns, num_columns)
		for column in dooming_columns:
			if column not in doomed_columns:
				doomed_columns.append(column)

	return doomed_columns
	
func get_expanding_status():
	return is_expanding

func set_expanding_status(expanding):
	is_expanding = expanding

func is_destroyed_on_battle_end(tile: Tile):
	if tile.has_any_status(destroyed_battle_end):
		return true
		
	if tile.has_all_statuses([TileStatus.DICE, TileStatus.BLEED]) and Game.enemy.get_unit_name() == "Omelas":
		return true
	
	if tile.has_status(TileStatus.BOMB):
		if Game.enemy.get_unit_name() == "Paradigm" or Game.enemy.get_unit_name() == "Copycat":
			return true
		else:
			return false
			
	return false
func set_doomed_rows(doomed_rows):
	dooming_rows = doomed_rows

func clear_doomed_rows():
	dooming_rows.clear()

func fill_board(instant: = false, ignore_lock: = false):
	if prevent_filling:
		return


	if restock_locked and ( not instant and not ignore_lock):
		return

	prepare_queue()
	fill_queue()

	var doomed_columns: = get_doomed_columns()
	var doomed_rows: = get_doomed_rows()

	var immediate_queued_tiles: = queue.get_tiles(true)
	rng.fill.shuffle(immediate_queued_tiles)
	for queued_tile in immediate_queued_tiles:
		var coord: = queue.get_queued_tile_coord(queued_tile)
		var is_doomed: bool = coord.x in doomed_columns
		var needed_tiles = get_column_needed_tiles(coord.x)
		for tile in get_column(coord.x):
			if Callbacks.TILE_BOARD_BATTLE_END.REMOVE:
				if is_destroyed_on_battle_end(tile):
					needed_tiles += 1
			if (!tile.will_exist_on_turn_end()) and get_expanding_status() == false:
				needed_tiles += 1
			if tile.has_status(TileStatus.ACID) and get_expanding_status() == false:
				if tile.get_status(TileStatus.ACID).will_fall_on_turn_end():
					needed_tiles += 1
					
		var is_row_doomed: bool = (needed_tiles - coord.y - 1) in doomed_rows

		if queued_tile.is_type(TileType.NONE):
			if is_doomed or is_row_doomed:
				var defense_chance: = float(Game.balance.defense_in_bag) / float(Game.balance.defense_in_bag + Game.balance.damage_in_bag)
				if Game.random.randf() <= defense_chance:
					queued_tile.set_type(TileType.DEFENSE)
				else:
					queued_tile.set_type(TileType.DAMAGE)
			else:
				queued_tile.set_type(pop_from_bag())

		var can_crit: bool = queued_tile.has_status(TileStatus.DEFAULT)
		if is_doomed or is_row_doomed or main.tutorial.active:
			can_crit = false
		else:
			var queue_status: QueueStatus = queued_tile.get_status(TileStatus.QUEUE)
			if queue_status != null and queue_status.force_roll_crit:
				can_crit = true
		
		if can_crit and not Game.player.crits_are_wildcards() and roll_crit():
			#print(needed_tiles - coord.y - 1)
			#print(queued_tile.faces)
			#print(doomed_rows)
			#print("---------")
			queued_tile.add_status(TileStatus.CRIT)
			AchievementManager.rolled_crit()

	queue.clear_targeted_coords()

	is_restocking = true
	update_state()

	var shuffled_indices = range(num_columns)
	shuffled_indices.shuffle()
	var last_index = shuffled_indices[-1]

	var columns_to_fill = {}
	for x in shuffled_indices:
		var needed_tiles: = get_column_needed_tiles(x)
		if needed_tiles > 0:
			columns_to_fill[x] = needed_tiles
			filling_columns += 1

	for x in columns_to_fill:
		var needed_tiles = columns_to_fill[x]
		_fill_column(x, needed_tiles, instant)
		if not instant and x != last_index:
			await Game.timeout(0.16)

	if filling_columns > 0:
		await all_columns_filled

	await wait_for_idle_tiles()
	is_restocking = false

	update_state()
	tiles_updated.emit()
