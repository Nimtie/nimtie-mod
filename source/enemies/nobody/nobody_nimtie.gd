extends NobodyBoss

var tile_value

func _get_health_scaling():
	return [70,80,90,100]

func _init():
	super._init()
	Game.tile_board.clear_doomed_rows()
	next_move = "nimtie_a"

	moves = {
		nimtie_a = {
			next = "nimtie_b"
		}, 
		nimtie_b = {
			damage = {
				0: 8, 
				1: 10,
				2: 12,
				3: 14
			}, 
			percent = {
				0: .45,
				1: .55,
				3: .70
			},
			update_with_word = true,
			next = "nimtie_c" 
		}, 
		nimtie_c = {
			poison = {
				0: 2,
				1: 4,
				3: 6
			},
			percent = {
				0: .55,
				1: .65,
				3: .75
			},
			next = "nimtie_d"
			
		}, 
		nimtie_d = {
			travel = {
				0: 4,
				1: 6,
				3: 8
			},
			next = "nimtie_e"
		}, 
		nimtie_e = {
			damage = {
				0: 7,
				1: 8,
				2: 9,
			},
			next = {
				0: "nimtie_a", 
				3: "nimtie_b", 
			}, 
		}, 
	}



func display_intent():
	if next_move == "nimtie_a":
		add_intent(Intents.SHRINK_BOARD, {size_x = 4, size_y = 3})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)
	elif next_move == "nimtie_b":
		add_intent(NimtieMod.INTENTS.NIMTIE_MASS, {damage = get_attack_damage()})
		add_intent(Intents.APPLY_STATUS, {status = TileStatus.POISON, count = "?"})
		add_intent(Intents.EXPAND_BOARD, {size_x = 5, size_y = 5})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)
	elif next_move == "nimtie_c":
		add_intent(NimtieMod.INTENTS.APPLY_TRAVEL, {count = moves.nimtie_d.travel})
		add_intent(Intents.EXPAND_BOARD, {size_x = 4, size_y = 6})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)
	elif next_move == "nimtie_d":
		#add_intent(Intents.ATTACK, {damage = moves.nimtie_d.damage})
		add_intent(Intents.SHRINK_BOARD, {size_x = 3, size_y = 4})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)
	elif next_move == "nimtie_e":
		add_intent(Intents.ATTACK, {damage = moves.nimtie_e.damage})
		add_intent(Intents.EXPAND_BOARD, {size_x = 4, size_y = 3})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)

func nimtie_a():
	await animate_attack()
	#hit_player(moves.nimtie_a.damage)
	await tile_board.set_size(3, 4, null, null, false, .66)
	dooming_columns.clear()
	tile_board.clear_doomed_rows()
	await wait_for_idle()
	
func nimtie_b():
	await animate_attack()
	var damage: int = get_attack_damage()
	if damage > 0:
		hit_player(damage)
	set_tile_value(0)
	await tile_board.set_size(4, 4, null, null, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
	dooming_columns.clear()
	tile_board.clear_doomed_rows()
	await tile_board.set_size(5, 5, null, null, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
	nobody_poison()
	await wait_for_idle()

func nimtie_c():
	await animate_attack()
	await tile_board.set_size(6, 4, null, null, false, .66)
	dooming_columns.clear()
	tile_board.clear_doomed_rows()
	nimtie_c_travel()
	await wait_for_idle()


func nimtie_d():
	await animate_attack()
	#hit_player(moves.nimtie_d.damage)
	await tile_board.set_size(4, 3, null, null, false, .66)
	dooming_columns.clear()
	tile_board.clear_doomed_rows()
	await wait_for_idle()
	
func nimtie_e():
	await animate_attack()
	hit_player(moves.nimtie_e.damage)
	if Game.difficulty != 10:
		await tile_board.set_size(4, 4, null, null, false, .66)
	else:
		await tile_board.set_size(3, 4, null, null, false, .66)
	dooming_columns.clear()
	tile_board.clear_doomed_rows()
	await wait_for_idle()

func get_tile_value():
	return tile_value

func set_tile_value(value: int):
	tile_value = value

func get_damage_penalty():
	if Game.main.is_player_turn or get_tile_value() == null:
		set_tile_value(0)
	else:
		return get_tile_value()
	var right_col = tile_board.num_columns - 1
	var top_row = tile_board.num_rows - 1
	for tile in word_builder.tiles:
		if tile.get_coord().y == top_row or tile.get_coord().x == right_col:
			tile_value += tile.get_value()
	return get_tile_value()

func get_attack_damage():
	return maxi(0, moves.nimtie_b.damage - get_damage_penalty())

func _on_finished_updating_stats(_words):
	if main.is_player_turn and intent_container.intent_instances.all(func (intent)->bool:return not intent.anim_player.is_playing()):
		update_intents()

func nobody_poison():
	var max_tiles = 0
	var tiles: = get_tiles({
		effect_priority = EFFECT_PRIORITY.STATUS_ONLY, 
	})
	
	for tile in tiles:
		if max_tiles >= 7:
			break
		if (tile.get_coord().x == 4 or tile.get_coord().y == 4):
			if Game.random.randf_range(0,1) <= Game.enemy.moves.nimtie_c.percent:
				tile.add_status(TileStatus.POISON)
				tile.add_poofcloud(Globals.COLORS.POISON)
				max_tiles += 1

func nimtie_c_travel():
	var left_tiles: = get_tiles({
		amount = moves.nimtie_d.travel / 2,
		effect_priority = EFFECT_PRIORITY.STATUS_ONLY, 
		exclude_columns = [4,5]
	})
	
	var right_tiles: = get_tiles({
		amount = moves.nimtie_d.travel / 2,
		effect_priority = EFFECT_PRIORITY.STATUS_ONLY, 
		exclude_columns = [0,1,2,3]
	})
	
	for target_tiles in [left_tiles, right_tiles]:
		for tile in target_tiles:
			tile.add_status(NimtieMod.STATUSES.TRAVEL)
			tile.add_poofcloud(Globals.COLORS.PISS_ICE)

func unique_end_player_action() -> void:
	var cols = tile_board.num_columns
	var rows = tile_board.num_rows
	
	if next_move == "nimtie_a":
		dooming_columns = [3,4]
		if [rows, cols] == [5,5]:
			tile_board.set_doomed_rows([0])
	if next_move == "nimtie_b":
		if [rows, cols] == [5,4]:
			tile_board.set_doomed_rows([0])
	if next_move == "nimtie_c":
		tile_board.set_doomed_rows([0])
	if next_move == "nimtie_d":
		dooming_columns = [4,5]
		tile_board.set_doomed_rows([0])
	if next_move == "nimtie_e":
		if Game.difficulty != 10:
			dooming_columns = [4,5]
		else:
			dooming_columns = [3,4,5]
		
		
