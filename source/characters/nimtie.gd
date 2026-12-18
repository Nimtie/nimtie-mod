extends Player

var damage_sound = load("res://mods/nimtie_mod/sounds/e.wav")

func _init():
	id = "nimtie_mod:nimtie"
	max_health = 13
	health = 13
	starting_spells = ["nimtie_mod:expand"]

func register_callbacks(helper: CallbackHelper) -> void:
	helper.add_callback(Callbacks.MODIFY_SPELL_POOL.MAIN, 
	_modify_spell_pool, Callbacks.BASE_GAME_PRIORITY.FIRST)

func get_gender():
	if is_trans():
		return Gender.FEMALE
	else:
		return Gender.MALE

func _modify_spell_pool(pool: Dictionary[String, float]) -> void :
	var banned_spells: = NimtieMod.BANNED_SPELLS
	for spell_id in banned_spells:
		pool.erase(spell_id)
