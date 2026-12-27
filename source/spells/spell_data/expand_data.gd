extends SpellData

var CoordTarget = load("res://source/effects/coord_target.tscn")	


func register_callbacks(helper: CallbackHelper) -> void:
	CallbackManager.add_mod_callback(helper.mod, NimtieMod.CALLBACKS.END_PLAYER_ACTION, set_doomed_late)
	CallbackManager.add_mod_callback(helper.mod, NimtieMod.CALLBACKS.ON_EXPAND_EARLY, set_doomed_main)
	helper.add_callback(Callbacks.START_PLAYER_TURN.MAIN, set_doomed_main)
	helper.add_callback(Callbacks.TILE_BOARD_TURN_END.LATE, turn_end)
	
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
			
func turn_end():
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
