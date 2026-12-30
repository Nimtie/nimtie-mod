extends Status

var frame: int = 0
var travel_count: int
var virus_spots: TileDecor

func register_tile_callbacks(helper: CallbackHelper) -> void:
	helper.add_callback(Callbacks.WORD_BUILDER_ADD_BOARD_TILE_STATS.MAIN, 
		basic_harmful_status_callback.bind(NimtieMod.INTENTS.TRAVEL), 
		Callbacks.BASE_GAME_PRIORITY.FIRST)

func set_count(tile_count: int):
	travel_count = tile_count

func get_count() -> int:
	return travel_count

func get_sprite_frame() -> int:
		return Globals.TileStatusFrame[TileStatus.FROZEN]		
		
func setup_tile() -> void :
	virus_spots = tile_sprite.add_decoration(TILE_DECOR.VIRUS_SPOTS)

func update_decor() -> void:
	virus_spots.sprite.frame = frame

func cleanup_tile() -> void:
	virus_spots.remove()

func is_inner() -> bool:
	var num_columns = Game.tile_board.num_columns
	var num_rows = Game.tile_board.num_rows
	
	if tile.has_status(NimtieMod.STATUSES.TRAVEL) and tile.get_coord().x / (num_columns - 1) != 1 and tile.get_coord().y / (num_rows - 1) != 1:
		return true
	else:
		return false

func get_tooltip_context():
	return {inner = is_inner(), outer = !is_inner()}

func get_priority() -> int:
	return Callbacks.BASE_GAME_PRIORITY.FIRST

func get_status_value() -> int:	
	return Game.balance.bleed_damage
