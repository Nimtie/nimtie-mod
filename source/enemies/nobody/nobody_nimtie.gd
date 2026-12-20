extends NobodyBoss

func _get_health_scaling():
	return Enemies.NOBODY_HEALTH_SCALING[Globals.CHARACTERS.CHILD]

func _init():
	super._init()
	
	next_move = "nimtie_a"

	moves = {
		nimtie_a = {
			damage = {
				0: 4,
				1: 5,
				2: 6,
			},
			next = "nimtie_b"
		}, 
		nimtie_b = {
			damage = {
				0: 2, 
				1: 3,
				2: 4,
			}, 
			poison = {
				0: 7,
				1: 8,
				3: 9	
			},
			next = "nimtie_c" 
		}, 
		nimtie_c = {
			cursed = {
				0: 2,
				1: 4,
				3: 6
			},
			next = "nimtie_d"
			
		}, 
		nimtie_d = {
			damage = {
				0: 6,
				1: 7,
				2: 8,
			},
			count = {
				0: 1, 
				3: 2, 
			}, 
			next = "nimtie_a"
		}, 
	}


# TODO: Add custom intents when support is implemented
func display_intent():
	if next_move == "nimtie_a":
		add_intent(Intents.ATTACK, {damage = moves.nimtie_a.damage})
		add_intent(Intents.EXPAND_BOARD, {size_x = 4, size_y = 6})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)
	elif next_move == "nimtie_b":
		add_intent(Intents.ATTACK, {damage = moves.nimtie_b.damage})
		add_intent(Intents.APPLY_STATUS, {status = TileStatus.POISON, count = str(moves.nimtie_b.poison)})
		add_intent(Intents.EXPAND_BOARD, {size_x = 5, size_y = 5})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)
	elif next_move == "nimtie_c":
		add_intent(Intents.SHRINK_BOARD, {size_x = 4, size_y = 3})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)
	elif next_move == "nimtie_d":
		add_intent(Intents.ATTACK, {damage = moves.nimtie_d.damage})
		add_intent(Intents.EXPAND_BOARD, {size_x = 4, size_y = 4})
		add_intent(NimtieMod.INTENTS.ALTER_SPELL)

func nimtie_a():
	await animate_attack()
	hit_player(moves.nimtie_a.damage)
	dooming_columns = [5]
	await tile_board.set_size(6, 4, null, null, false, .66)
	tile_board.clear_doomed_rows()
	await wait_for_idle()
	
func nimtie_b():
	await animate_attack()
	dooming_columns = [4]
	hit_player(moves.nimtie_b.damage)
	await tile_board.set_size(5, 5, null, null, false, .66)
	
	var target_tiles: = get_tiles({
		amount = moves.nimtie_b.poison,
		effect_priority = EFFECT_PRIORITY.STATUS_ONLY,
	}) 
	
	for tile in target_tiles:
		tile.add_status(TileStatus.POISON)
		tile.add_poofcloud(tile.get_color())
	dooming_columns.clear()
	tile_board.clear_doomed_rows()
	await wait_for_idle()

func nimtie_c():
	await animate_attack()
	await tile_board.set_size(4, 3, null, null, false, .66)
	dooming_columns.clear()
	tile_board.clear_doomed_rows()
	await wait_for_idle()


func nimtie_d():
	await animate_attack()
	hit_player(moves.nimtie_d.damage)
	await tile_board.set_size(4, 4, null, null, false, .66)
	dooming_columns.clear()
	await wait_for_idle()

func unique_end_player_action() -> void:
	var cols = tile_board.num_columns
	var rows = tile_board.num_rows
	
	if next_move == "nimtie_a":
		tile_board.set_doomed_rows([0])
	if next_move == "nimtie_b":
		dooming_columns = [5]
		if [rows, cols] == [6, 4]:
			tile_board.set_doomed_rows([0])
	if next_move == "nimtie_c":
		dooming_columns = [4]
		if [rows, cols] == [5, 5]:
			tile_board.set_doomed_rows([0,1])
		else:
			tile_board.set_doomed_rows([0])
	if next_move == "nimtie_d":
		dooming_columns = [4,5]
