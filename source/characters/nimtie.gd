extends Player

const CRIT_CHANCE = {
	NimtieMod.CHARACTER: {
		MIN = 0.02, 
		MAX = 1.0, 
		DIVIDE_BY = 2.0, 
		MINIMUM_WORD_LENGTH = 4, 
		BONUS_PER_LETTER = 0.005, 
		WILDCARD = false, 
	},
}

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

func get_crit_chance() -> Dictionary:
	return CRIT_CHANCE[NimtieMod.CHARACTER]

func _modify_spell_pool(pool: Dictionary[String, float]) -> void :
	var banned_spells: = NimtieMod.BANNED_SPELLS
	for spell_id in banned_spells:
		pool.erase(spell_id)
