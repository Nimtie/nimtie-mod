extends "res://source/word_builder/word_builder.gd"

#TEMP

func update_stats() -> void :
	var words: = get_words()
	intent_container.reset_intents()

	reset_stats()

	updating_stats.emit(words)

	var mimic_tiles: int = 0

	var shimmering_tiles = []

	var word_tiles: = tile_board.get_tiles({sorted = true, in_word = true, include_ghost_tiles = true})
	for tile: Tile in word_tiles:
		add_word_tile_stats(tile)

		if tile.is_shimmering():
			shimmering_tiles.append(tile)

		if tile.has_status(TileStatus.MIMIC):
			mimic_tiles += 1

	var board_tiles = tile_board.get_tiles({sorted = true, in_word = false, include_ghost_tiles = true})
	for tile: Tile in board_tiles:
		add_board_tile_stats(tile)

		if tile.has_status(TileStatus.MIMIC):
			mimic_tiles += 1

	tile_defense = int(ceil(defense * defense_multiplier))

	post_tile_stats.emit(words)
	CallbackManager.call_callbacks(Callbacks.WORD_BUILDER_POST_TILE_STATS.values(), null, [self])

	damage = int(ceil(damage * damage_multiplier))
	defense = int(ceil(defense * defense_multiplier))

	is_damaging = damage != 0 or Intent.DAMAGE in intent_tiles
	is_healing = self_heal != 0 or Intent.HEAL in intent_tiles

	if main.is_player_turn and not is_submitting:
		if is_damaging:
			add_intent(Intent.DAMAGE, {damage = damage})

		if defense != 0 or Intent.DEFENSE in intent_tiles:
			add_intent(Intent.DEFENSE, {defense = defense})

		if is_healing:
			add_intent(Intent.HEAL, {heal = self_heal})

		if bruise > 0:
			add_intent(Intent.BRUISE, {damage = bruise})

		if damage_multiplier > 1:
			add_intent(Intent.DAMAGE_MULTIPLIER, {multiplier = damage_multiplier})

		if defense_multiplier > 1:
			add_intent(Intent.DEFENSE_MULTIPLIER, {multiplier = defense_multiplier})

	if slot_damage > 0 and not spiked_slot_damage_dealt:
		add_intent(Intent.SPIKED_SLOTS, {damage = slot_damage})

	for spell in player.get_spells():
		var spell_damage: int = spell.get_laced_damage()
		if spell_damage > 0:
			laced_damage += spell_damage

	if laced_damage > 0 and not player.laced_damage_dealt:
		add_intent(Intent.LACED, {damage = laced_damage})

	for intent in SIMPLE_DAMAGE_INTENTS:
		if intent in intent_tiles:
			add_intent(intent, {damage = intent_value[intent]})

	if mimic_tiles > 0:
		add_intent(Intent.MIMIC, {count = mimic_tiles})

	if repeat_word != "":
		if repeat_word_is_mystery:
			add_warning(WARNINGS.REPEAT_WORD)
		else:
			add_warning(WARNINGS.REPEAT_WORD, {word = repeat_word})

	if not words.all_valid and tiles.size() > 0:
		for sub_list in words.sub_lists:
			var has_invalid_mystery: = false
			if not sub_list.all_valid:
				for tile in sub_list.tiles:
					if tile.has_status(TileStatus.MYSTERY):
						has_invalid_mystery = true
						break

			if has_invalid_mystery:
				add_warning(WARNINGS.MYSTERY)
				break

	if word_contains_ghost:
		add_warning(WARNINGS.WORD_CONTAINS_GHOST)
	elif ghost_contains_word:
		add_warning(WARNINGS.GHOST_CONTAINS_WORD)

	var has_warning: = false
	for warning_id in WARNING_PRIORITY:
		if warning_id in warnings:
			has_warning = true
			word_hint.set_warning("misc/word_warnings/" + warning_id, warnings[warning_id])
			break

	if not has_warning:
		word_hint.reset_warning()

	if main.is_player_turn and not is_submitting and words.maximum_length > 0 and SaveManager.get_show_crit_chance_enabled():
		if tile_board.crit_chance > 0 and tile_board.restock_depth > 0:
			var player_crit_chance
			if player.id != "nimtie_mod:nimtie":
				player_crit_chance = player.get_crit_chance()
			else:
				player_crit_chance = Globals.CRIT_CHANCE2.nimtie
			var crit_bonus = tile_board.calculate_crit_bonus(words.sub_lists)
			var next_chance = tile_board.calculate_added_crit_chance(crit_bonus)
			var is_wildcard: bool = player.crits_are_wildcards()
			var context = {
				chance = "%.1f" % [next_chance * 100.0], 
				bonus = "%.1f" % [player_crit_chance.BONUS_PER_LETTER * 100.0], 
				truncated_chance = "%.0f" % [next_chance * 100.0], 
				natural = player.has_natural_crit_chance(), 
				wildcard = is_wildcard, 
			}
			if is_wildcard:
				context.name_override = "wildcard_chance"

			add_intent(Intent.CRIT_CHANCE, context)

	if tile_board.double_vision and main.is_player_turn and not is_submitting and not word_tiles.is_empty():
		if word_tiles[0].is_left_half_tile():
			add_intent(Intent.DOUBLE_VISION_LEFT)
		else:
			add_intent(Intent.DOUBLE_VISION_RIGHT)

	finished_updating_stats.emit(words)
	intent_container.update_intents(false, true)
