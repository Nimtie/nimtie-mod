extends Spell


var first_face
var second_face
var tile: Tile
#var inflation_sound = load("res://mods/nimtie_mod/sounds/balloon_inflate.wav")
#var deflation_sound = load("res://mods/nimtie_mod/sounds/balloon_deflate.wav")
var rub_sound = load("res://mods/nimtie_mod/sounds/balloon_rub.wav")
var CoordTarget = load("res://source/effects/coord_target.tscn")


func get_applied_face(use_rng: RNG = rng.move) -> String:
	var bigram: = Letters.pick_from_pool(Letters.BIGRAMS, use_rng, {
		must_have_vowel = true, 
		min_weight = 0.5, 
		backup_cutoff = 0.5, 
	})
	var replace_character = use_rng.randi_range(0, 1)
	for letter in bigram:
		if letter in Letters.CONSONANTS:
			replace_character = bigram.find(letter)
	bigram[replace_character] = "*"
	return bigram

func insertStatusesFunction(statuses: Variant, chance_for_status: float, 
					specific_status_chance: Array[float], letters: Variant,
					max_tiles: int, expandedSize = [5,5], expanded_column: int = 5, typing: bool = false, slashed = false, compatible = false, args: Variant = func(): return[]):
	var tile_num = 0
	var faceussies = ""
	var statussies = ""
	var argussies = []
	
	if !tile_board.has_flag("phone_board") and Game.enemy.get_unit_name() != "Nobody":
		expandedSize = [5,5]
	
	for i in expandedSize[0] - 1:
		faceussies = letters.call()
		statussies = statuses.call()
		argussies = args.call()
		if tile_board.queue.capital_stall == 10:
			tile_board.queue.capital_stall = 5
		if tile_board.queue.period_stall == 10:
			tile_board.queue.period_stall = 5
		
		if Game.enemy.get_unit_name() == "Big Sister":
			if Game.enemy.next_move == "eclipse" and Game.enemy.times_performed_move.eclipse > 0:
				if i <= 1:
					continue
		
		if slashed == true:
			first_face = Letters.get_random_letter(null, Game.random)
			second_face = Letters.get_random_letter(null, Game.random, [first_face])
	
		if (Game.random.randf_range(0,1) <= chance_for_status and tile_num < max_tiles):
			if compatible:
				var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
				if !faceussies.is_empty():
					expanded_tiles.set_face(faceussies)
					expanded_tiles.remove_face_statuses()
					tile_board.queue.capital_stall = 0
					tile_board.queue.period_stall = 0
				for j in range(statussies.size()):
					if Game.random.randf_range(0,1) <= specific_status_chance[j]:
						if j == 0:
							expanded_tiles.add_status(statussies[0], argussies)
						else:
							expanded_tiles.add_status(statussies[1])
				expanded_tiles.set_type(tile_board.pop_from_bag())
				tile_board.queue.queue_tile(expanded_tiles, false, false, Vector2i(i, 0))
				tile_board._add_tile_at(i, true)
				await tile_board.wait_for_idle_tiles()		

			elif Game.random.randf_range(0,1) <= specific_status_chance[0]:	
				var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
				if Game.enemy.get_unit_name() == "Big Sister":
					argussies.add_status(TileStatus.RAD)
					argussies.set_face(Letters.get_random_letter(tile_board.get_letter_census()))
					argussies.set_type(tile_board.pop_from_bag())
				else:
					if !faceussies.is_empty():
						expanded_tiles.set_face(faceussies)
						expanded_tiles.remove_face_statuses()
						tile_board.queue.capital_stall = 0
						tile_board.queue.period_stall = 0
				expanded_tiles.add_status(statussies[0], argussies)
				if typing: 
					expanded_tiles.set_type(Game.random.pick_random([TileType.DAMAGE, TileType.DEFENSE]))
				else:	
					expanded_tiles.set_type(tile_board.pop_from_bag())
				if slashed:
					expanded_tiles.set_slashed([first_face, second_face])
				tile_board.queue.queue_tile(expanded_tiles, false, false, Vector2i(i, 0))
				tile_board._add_tile_at(i, true)
				await tile_board.wait_for_idle_tiles()
			else:
				var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
				if !faceussies.is_empty():
					expanded_tiles.set_face(faceussies)
					expanded_tiles.remove_face_statuses()
					tile_board.queue.capital_stall = 0
					tile_board.queue.period_stall = 0
				expanded_tiles.add_status(statussies[1], argussies)
				if typing: 
					expanded_tiles.set_type(Game.random.pick_random([TileType.DAMAGE, TileType.DEFENSE]))
				else:	
					expanded_tiles.set_type(tile_board.pop_from_bag())
				tile_board.queue.queue_tile(expanded_tiles, false, false, Vector2i(i, 0))
				tile_board._add_tile_at(i, true)
				await tile_board.wait_for_idle_tiles()
				
			
		else:
			var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
			expanded_tiles.set_type(tile_board.pop_from_bag())
			if tile_board.roll_crit():
				expanded_tiles.add_status(TileStatus.CRIT)
			else:
				expanded_tiles.add_status(TileStatus.DEFAULT)
			tile_board.queue.queue_tile(expanded_tiles, false, false, Vector2i(i, 0))
			tile_board._add_tile_at(i, true)
			await tile_board.wait_for_idle_tiles()
			continue
			
		
		tile_num += 1
			
	if !tile_board.has_flag("phone_board") and Game.enemy.get_unit_name() != "Nobody":
		expandedSize = [5,5]
		
	for i in expandedSize[1]:
		faceussies = letters.call()
		statussies = statuses.call()
		argussies = args.call() 
		if tile_board.queue.capital_stall == 10:
			tile_board.queue.capital_stall = 5
		if tile_board.queue.period_stall == 10:
			tile_board.queue.period_stall = 5
		
		if slashed == true:
			first_face = Letters.get_random_letter(null, Game.random)
			second_face = Letters.get_random_letter(null, Game.random, [first_face])
			
		if (statussies.has(TileStatus.ACID) and i == 4) or (statussies.has(NimtieMod.STATUSES.TRAVEL) and i == 0):
			var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
			expanded_tiles.add_status(TileStatus.DEFAULT)
			expanded_tiles.set_face(Letters.get_random_letter(tile_board.get_letter_census()))
			expanded_tiles.set_type(tile_board.pop_from_bag())
			tile_board.queue.insert_queued_tile_at(expanded_tiles, Vector2i(expanded_column, 0))
			continue
		
		if (Game.random.randf_range(0,1) <= chance_for_status and tile_num < max_tiles):
			print("Tile")
			if compatible:
				var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
				if !faceussies.is_empty():
					expanded_tiles.set_face(faceussies)
					expanded_tiles.remove_face_statuses()
					tile_board.queue.capital_stall = 0
					tile_board.queue.period_stall = 0
				for j in range(statussies.size()):
					if Game.random.randf_range(0,1) <= specific_status_chance[j]:
						if j == 0:
							expanded_tiles.add_status(statussies[0], argussies)
						else:
							expanded_tiles.add_status(statussies[1])
				expanded_tiles.set_type(tile_board.pop_from_bag())
				tile_board.queue.insert_queued_tile_at(expanded_tiles, Vector2i(expanded_column - 1, 0))
				await tile_board.wait_for_idle_tiles()
			
			elif Game.random.randf_range(0,1) <= specific_status_chance[0]:
				var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
				
				if Game.enemy.get_unit_name() == "Big Sister":
					argussies.add_status(TileStatus.RAD)
					argussies.set_face(Letters.get_random_letter(tile_board.get_letter_census()))
					argussies.set_type(tile_board.pop_from_bag())
				else:
					if !faceussies.is_empty():
						expanded_tiles.set_face(faceussies)
						expanded_tiles.remove_face_statuses()
						tile_board.queue.capital_stall = 0
						tile_board.queue.period_stall = 0
				expanded_tiles.add_status(statussies[0], argussies)
				if typing: 
					expanded_tiles.set_type(Game.random.pick_random([TileType.DAMAGE, TileType.DEFENSE]))
				else:	
					expanded_tiles.set_type(tile_board.pop_from_bag())
				if slashed:
					expanded_tiles.set_slashed([first_face, second_face])
				tile_board.queue.insert_queued_tile_at(expanded_tiles, Vector2i(expanded_column - 1, 0))
				
			else: 
				var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
				expanded_tiles.add_status(statussies[1], argussies)
				if !faceussies.is_empty():
					expanded_tiles.set_face(faceussies)
					expanded_tiles.remove_face_statuses()
					tile_board.queue.capital_stall = 0
					tile_board.queue.period_stall = 0
				if typing: 
					expanded_tiles.set_type(Game.random.pick_random([TileType.DAMAGE, TileType.DEFENSE]))
				else:	
					expanded_tiles.set_type(tile_board.pop_from_bag())
					tile_board.queue.insert_queued_tile_at(expanded_tiles, Vector2i(expanded_column - 1, 0))	
		
		else:
			var expanded_tiles = tile_board.queue.generate_queued_tile(null, true, tile_board.get_letter_census())
			expanded_tiles.set_type(tile_board.pop_from_bag())
			tile_board.queue.insert_queued_tile_at(expanded_tiles, Vector2i(expanded_column - 1, 0))
			continue
		

		tile_num += 1
	

	
func _use():
	

	AudioManager.play_sound(rub_sound, 1.5, 2.0)
	
	var targets = tile_board.get_targeted_coords()
	
	if targets.size() > 0:
		for target in targets:
			target.clear()	
	
	tile_board.set_expanding_status(true)
	
	await CallbackManager.await_callbacks([CallbackManager.get_mod_callback_id(NimtieMod.CALLBACKS.ON_EXPAND_EARLY)], null)
	
	if has_curse(CURSE.CURSED):
		Game.balance.capital_period_chance = 0.15
		Game.balance.bigram_chance = 0.2
		Game.balance.bigram_become_trigram_chance = 0.35
	
	init_expanded_board()
	
	if Game.enemy.get_unit_name() == "Receiver" and tile_board.has_flag("phone_board"):
		await tile_board.set_size(3, 4, 0, 0, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
	elif Game.enemy.get_unit_name() == "Nobody" and Game.enemy.next_move == "nimtie_a":
		await tile_board.set_size(5, 5, null, null, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
	elif Game.enemy.get_unit_name() == "Nobody" and Game.enemy.next_move == "nimtie_b":
		await tile_board.set_size(4, 5, null, null, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
	elif Game.enemy.get_unit_name() == "Nobody" and Game.enemy.next_move == "nimtie_c":
		await tile_board.set_size(4, 4, null, null, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
		init_expanded_board_late()
		await tile_board.set_size(5, 5, null, null, false, .66, TileBoard.ExpandMode.CENTER)
	elif Game.enemy.get_unit_name() == "Nobody" and Game.enemy.next_move == "nimtie_d":
		await tile_board.set_size(4, 4, null, null, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
	elif Game.enemy.get_unit_name() == "Nobody" and Game.enemy.next_move == "nimtie_e":
		await tile_board.set_size(6, 4, null, null, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
	else:
		await tile_board.set_size(5, 5, null, null, false, .66, TileBoard.ExpandMode.TOP_RIGHT)
	
	for target in targets:
		var coord = tile_board.get_status_coord(target)
		var coord_target = CoordTarget.instantiate()
		tile_board.set_coord_status(coord, coord_target)
	
	if has_curse(CURSE.CURSED):
		Game.balance.capital_period_chance = 0.025
		Game.balance.bigram_chance = 0.05
		Game.balance.bigram_become_trigram_chance = 0.25
	
	tile_board.set_expanding_status(false)
	_post_use()


func turn_end():
	await tile_board.settle_board()
	
func init_expanded_board():
	var enemy_name = Game.enemy.get_unit_name()
	
	if enemy_name == "Noppy":
		insertStatusesFunction(func(): return [TileStatus.ASH], 0.8, [1.0], func (): return ["z"], 7)
	elif enemy_name == "Soppy":
		insertStatusesFunction(func(): return [TileStatus.ASH], 0.8, [1.0], func (): return ["mi"], 6)
	elif enemy_name == "Stoker":
		insertStatusesFunction(func(): return [TileStatus.COAL], 0.6, [1.0], func (): return [], 6)
	elif enemy_name == "Broker":
		insertStatusesFunction(func(): return [TileStatus.MONEY], 0.1, [1.0], func (): return ["*"], 2)
	elif enemy_name == "Bookworm":
		insertStatusesFunction(func(): return [TileStatus.SPICY], 0.7, [1.0], func (): return [], 7)
	elif enemy_name == "Milkworm":
		insertStatusesFunction(func(): return [TileStatus.GUNK], 0.5, [1.0], func (): return [], 6)
	elif enemy_name == "People":
		insertStatusesFunction(func(): return [TileStatus.POISON], 0.25, [1.0], func (): return [], 4)
	elif enemy_name == "Fat Cat":
		insertStatusesFunction(func(): return [TileStatus.BLEED], 0.30, [1.0], func (): return [], 3)
	elif enemy_name == "Purrgeoisie":
		insertStatusesFunction(func(): return [TileStatus.BRUISE], 0.30, [1.0], func (): return [], 4)
	elif enemy_name == "Omelas":
		insertStatusesFunction(func(): return [TileStatus.DICE, TileStatus.BLEED], 0.15, [1.0, 1.0], func (): return [], 2, [5,5], 5, false, false, true, func(): return randi_range(1, Game.enemy.moves.all.max_dice))
	elif enemy_name == "Anti-Sex Worker":
		insertStatusesFunction(func(): return [TileStatus.BLEED], 0.35, [1.0], func (): return [], 4)
	elif enemy_name == "Sex Traitor":
		insertStatusesFunction(func(): return [TileStatus.BLEED], 0.5, [1.0], func (): return [], 5)
	elif enemy_name == "Snowball":
		insertStatusesFunction(func(): return [TileStatus.ASH], 0.85, [1.0], func (): return [], 8)
	elif enemy_name == "Paddlers":
		insertStatusesFunction(func(): return [TileStatus.GAY], 0.55, [1.0], func (): return [], 6, [5,5], 5, true)
	elif enemy_name == "Social Climbers":
		insertStatusesFunction(func(): return [TileStatus.ASH, TileStatus.BLEED], 0.1, [0.5, 0.5],  func (): return [Game.random.pick_random(["♥", "♦", "♠", "♣"])], 2)
	elif enemy_name == "Freezer":
		insertStatusesFunction(func(): return [TileStatus.FROZEN], 0.1, [1.0], func(): return ["*"], 2)
	elif enemy_name == "Foreign Body":	
		insertStatusesFunction(func(): return [TileStatus.FROZEN], 0.2, [1.0], func(): return ["/"], 3, [5,5], 5, false, true)
	elif enemy_name == "Liquid Human":
		insertStatusesFunction(func(): return [TileStatus.BLEED], 0.2, [1.0], func(): return [Letters.get_random_bigram(null, Game.random)], 2)
	elif enemy_name == "Proto-Cop":
		insertStatusesFunction(func(): return [TileStatus.BLEED], 0.2, [1.0], func(): return [Letters.get_random_trigram(Game.random)], 1)
	elif enemy_name == "Strawman":
		insertStatusesFunction(func(): return [TileStatus.BOMB], 0.1, [1.0], func (): return [], 2, [5,5], 5, false, false, false, func (): return 1)
	elif enemy_name == "Housebroken":
		insertStatusesFunction(func(): return [TileStatus.BOMB], 0.1, [1.0], func (): return [], 2, [5,5], 5, false, false, false, func (): return 1)
	elif enemy_name == "Greeb":
		insertStatusesFunction(func(): return [TileStatus.ASH], 0.3, [1.0], func (): return [], 5)	
	elif enemy_name == "Dew Jubilist":
		insertStatusesFunction(func(): return [TileStatus.ACID], 0.45, [1.0], func (): return [], 5)
	elif enemy_name == "Dew Jubajalist":
		insertStatusesFunction(func(): return [TileStatus.ACID], 0.45, [1.0], func (): return [], 4)
	elif enemy_name == "Xrafstar": 
		if Game.enemy.next_move == "pollute":
			insertStatusesFunction(func(): return [TileStatus.POOP], 0.9, [1.0], func (): return [], 8)
		elif Game.enemy.next_move == "extrude" and Game.enemy.times_performed_move.pollute > 0:
			insertStatusesFunction(func(): return [TileStatus.POISON], 0.4, [1.0], func (): return [], 4)
	elif enemy_name == "Pseud":
		insertStatusesFunction(func(): return [TileStatus.POOP], 0.9, [1.0], func (): return [], 8)
	elif enemy_name == "Big Sister":
		if Game.enemy.next_move == "roll" or (Game.enemy.next_move == "eclipse" and Game.enemy.times_performed_move.eclipse > 0):
			insertStatusesFunction(func(): return [TileStatus.SHADOW], 1.0, [1.0], func (): return [], 9, [5,5], 5, false, false, false, func(): return TileInfo.create())
	elif enemy_name == "Prole Service":
		insertStatusesFunction(func(): return [TileStatus.DEFAULT], 0.3, [1.0], func (): return [Game.random.pick_random(Letters.STANDARD_NUMBERS)], 4)
	elif enemy_name == "Receiver":
		if Game.enemy.next_move == "smash":
			insertStatusesFunction(func(): return [TileStatus.DEFAULT], 0.3, [1.0], func (): return [Game.random.pick_random(Letters.STANDARD_NUMBERS)], 4)
		elif Game.enemy.next_move == "bash":
			insertStatusesFunction(func(): return [TileStatus.DEFAULT], 1, [1.0], func (): if Game.random.randi_range(1,9) == 1: return ["*"] else: return [Game.random.pick_random(Letters.STANDARD_NUMBERS)], 3, [4,0])
	elif enemy_name == "Herrara":
		insertStatusesFunction(func(): return [TileStatus.BRUISE], 0.4, [1.0], func(): return [], 5)
	elif enemy_name == "Juvenile":
		insertStatusesFunction(func(): return [TileStatus.BRUISE, TileStatus.BLEED], 0.4, [0.5,0.5], func(): return [], 5)
	elif enemy_name == "Rubber Animal":
		insertStatusesFunction(func(): return [TileStatus.BLEED], 0.05, [1.0], func(): return ["*"], 1)
	elif enemy_name == "Pink Rubber Animal":
		insertStatusesFunction(func(): return [TileStatus.BLEED], 0.1, [1.0], func(): return [get_applied_face(Game.random)], 2)
	elif enemy_name == "Paradigm":
		insertStatusesFunction(func(): return [TileStatus.BOMB], 0.1, [1.0], func(): return [], 2, [5,5], 5, false, false, false, func (): return 1)
	elif enemy_name == "Copycat":
		insertStatusesFunction(func(): return [TileStatus.BOMB], 0.1, [1.0], func(): return [Game.random.pick_random(Letters.WILDCARD_GROUPS.keys())], 2, [5,5], 5, false, false, false, func (): return 1)
	elif enemy_name == "Umami":
		insertStatusesFunction(func(): return [TileStatus.LINKED, TileStatus.BLEED], 0.40, [1.0, 0.33], func(): return [], 4, [5,5], 5, false, false, true, func(): return Game.random.pick_random([Globals.LinkColor.COBALT, Globals.LinkColor.GOLD, Globals.LinkColor.GRAY]))
	elif enemy_name == "Salt":
		insertStatusesFunction(func(): return [TileStatus.LINKED], 0.45, [1.0], func(): return [], 4, [5,5], 5, false, false, false, func(): return Game.random.pick_random([Globals.LinkColor.COBALT, Globals.LinkColor.GOLD, Globals.LinkColor.GRAY]))
	elif enemy_name == "New Cop":
		insertStatusesFunction(func(): return [TileStatus.BRUISE], 0.3, [1.0], func(): return [], 4)
	elif enemy_name == "Sheriff":
		insertStatusesFunction(func(): return [TileStatus.BRUISE], 0.3, [1.0], func(): return [], 4)	
	elif enemy_name == "Oenone":
		insertStatusesFunction(func(): return [TileStatus.BLEED], 0.35, [1.0], func(): return [], 4)
	elif enemy_name == "Parasite":
		insertStatusesFunction(func(): return [TileStatus.ETERNAL], 0.15, [1.0], func(): return [], 2)
	elif enemy_name == "Bammon":
		insertStatusesFunction(func(): return [TileStatus.CRIT], 0.1, [1.0], func(): return Letters.get_random_swap().split(), 2, [5,5], 5, true)	
	elif enemy_name == "Chimera":
		insertStatusesFunction(func(): return [TileStatus.GHOST], 0.4, [1.0], func(): return [], 5)
	elif enemy_name == "Stickbug":
		insertStatusesFunction(func(): return [TileStatus.MIMIC], 0.25, [1.0], func(): return [], 2)
	elif enemy_name == "Nobody":
		if Game.enemy.next_move == "nimtie_b":
			insertStatusesFunction(func(): return [NimtieMod.STATUSES.TRAVEL], Game.enemy.moves.nimtie_b.percent, [1.0], func(): return [], 7, [4,5], 4)
	else:
		insertStatusesFunction(func(): return [TileStatus.DEFAULT], 0.0, [0.0], func(): return [], 9)
func init_expanded_board_late():
	var enemy_name = Game.enemy.get_unit_name()
	if enemy_name == "Nobody" and Game.enemy.next_move == "nimtie_c":
		insertStatusesFunction(func(): return [TileStatus.POISON], Game.enemy.moves.nimtie_c.percent, [1.0], func(): return [], 7, [5,5], 5)
