extends SpellData

func register_callbacks(helper: CallbackHelper) -> void:
	CallbackManager.add_mod_callback(helper.mod, NimtieMod.CALLBACKS.END_PLAYER_ACTION, set_doomed_late)
	CallbackManager.add_mod_callback(helper.mod, NimtieMod.CALLBACKS.ON_EXPAND_EARLY, set_doomed_main)
	
	
	helper.add_callback(Callbacks.START_PLAYER_TURN.MAIN, set_doomed_main)
	

#func expand_nobody(): 
#	var rows: int = Game.tile_board.num_rows
#	var cols: int = Game.tile_board.num_columns
#	if Game.enemy.get_unit_name() == "Nobody" and [rows,cols] == [5,5] and Game.enemy.next_move == "nimtie_c":
#		var expand = preload("res://mods/nimtie_mod/source/spells/expand.gd")
#		var expand2 = expand.new(SpellData.new())
#		expand2.init_expanded_board_late()
	
func set_doomed_main() -> void:
	var rows: int = Game.tile_board.num_rows
	var cols: int = Game.tile_board.num_columns
	if Game.enemy.get_unit_name() != "Nobody":
		if [rows, cols] == [5,5] or Game.tile_board.get_expanding_status():
			Game.enemy.dooming_columns = [4]
	else:
		if Game.enemy.next_move == "nimtie_a" and Game.tile_board.get_expanding_status():
			Game.enemy.dooming_columns = [3,4]
		elif Game.enemy.next_move == "nimtie_e" and Game.tile_board.get_expanding_status():
			Game.enemy.dooming_columns = [3,4,5]
	
func set_doomed_late() -> void:
	var rows: int = Game.tile_board.num_rows
	var cols: int = Game.tile_board.num_columns
	if Game.enemy.get_unit_name() != "Nobody":
		if [rows, cols] == [5,5]:
			Game.enemy.dooming_columns = [4]
			Game.tile_board.set_doomed_rows([0])
