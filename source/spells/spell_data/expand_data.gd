extends SpellData

func register_callbacks(helper: CallbackHelper) -> void:
	CallbackManager.add_mod_callback(helper.mod, NimtieMod.CALLBACKS.END_PLAYER_ACTION, set_doomed_late)
	helper.add_callback(Callbacks.START_PLAYER_TURN.MAIN, set_doomed_main)
	

func set_doomed_main() -> void:
	if Game.enemy.get_unit_name() != "Nobody":
		Game.enemy.dooming_columns = [4]
	else:
		if Game.enemy.next_move == "nimtie_a":
			Game.enemy.dooming_columns = [3,4]
		elif Game.enemy.next_move == "nimtie_e":
			Game.enemy.dooming_columns = [3,4,5]
	
func set_doomed_late() -> void:
	if Game.enemy.get_unit_name() != "Nobody":
		Game.enemy.dooming_columns = [4]
		Game.tile_board.set_doomed_rows([0])
