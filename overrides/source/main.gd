extends "res://source/main.gd"

func start_ending_player_turn(ignore_spell_use: bool = false, submit_word_builder_if_possible: = true) -> void:
	is_player_turn = false
	player_has_taken_turn = true
	game_state_updated.emit()
	Game.stop_turn_timers.emit()
	Game.player.pre_turn_ended.emit()

	if menu_controller.is_active():
		await menu_controller.try_full_close()
		await spell_container.show_spells()

	var minigames: = get_tree().get_nodes_in_group(&"minigame")
	for minigame: Minigame in minigames:
		minigame.cancel()

	if player.is_selecting():
		player.cancel_selection()
	elif player.is_using_spell() and not ignore_spell_use:
		await player.stopped_using_spell

	var submit_word_builder: = false
	if not word_builder.is_submitting:
		if submit_word_builder_if_possible and word_builder.can_submit():
			submit_word_builder = true
			word_builder.is_submitting = true
		elif word_builder.get_all_tiles().size() > 0:
			await word_builder.remove_tiles()
			word_builder.update_stats()
			await tile_board.wait_for_idle_tiles()
			await Game.timeout(0.5)

	await word_builder.on_player_turn_ending()
	await CallbackManager.await_callbacks([CallbackManager.get_mod_callback_id(NimtieMod.CALLBACKS.END_PLAYER_ACTION)], null)	
	await enemy.end_player_action()

	if submit_word_builder:
		word_builder.confirm_word()
