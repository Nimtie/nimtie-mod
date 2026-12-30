class_name NimtieMod
extends Mod


const ID="nimtie_mod:"
const CALLBACKS = {
	END_PLAYER_ACTION = ID + "player_action_ended",
	ON_EXPAND_EARLY = ID + "expanded_early",
	BOARD_SIZE_CHANGE_LATE = ID + "size_change_late"
	}
const CHARACTER = "nimtie"

const INTENTS: Dictionary[String, String] = {
	ALTER_SPELL = ID + "alter_spell",
	TRAVEL = ID + "travel",
	NIMTIE_MASS = ID + "nimtie_mass",
	APPLY_TRAVEL = ID + "apply_travel"
}

const INTENT_FRAME = {
	INTENTS.ALTER_SPELL: 0,
	INTENTS.TRAVEL: 1,
	INTENTS.APPLY_TRAVEL: 1,
	INTENTS.NIMTIE_MASS: 2
}

const SPELLS: Dictionary[String, String] = {
	DIAGONAL_BOARD_SHEAR = ID+"diagonal_board_shear",
	UWUIFIED_WORD = ID+"uwuified_word",
	EXPAND = ID+"expand",
	BETTER_EXPAND = ID+"better_expand",
	HODGE_PODGE = ID+"hodge_podge"
}

const BANNED_SPELLS: Array[String] = [
	Globals.SPELLS.TWO_POINT_LEADING,
	Globals.SPELLS.RED_LETTER
]

const STATUSES={
	TRAVEL = ID + "travel"
}
	

func _init() -> void:
	print("Nimtie Mod initialized")
	
	#CharacterLoader.add_character("nimtie", "nimtie_mod:expand",preload("res://mods/nimtie_mod/arte/characters/nimtie_icons.png"))
	#CharacterLoader.custom_spell_upgrades["nimtie_mod:expand"]="nimtie_mod:better_expand"
	#CharacterLoader.speech_bubbles["nimtie"]=["res://mods/nimtie_mod/arte/bubbles/nimtie_speech_bubble.png","res://mods/nimtie_mod/arte/bubbles/nimtie_speech_bubble_tail.png"]
func _post_mods_loaded() -> void:
	print("Nimtie Sees All (Mods)")
	
func reserve_callbacks() -> void:
	for callback_id in CALLBACKS.values():
		CallbackManager.reserve_callback(self, callback_id)
	

func register_callbacks(helper: CallbackHelper) -> void:
	helper.add_callback(Callbacks.REGISTER_SPELLS.MOD, register_spells,0)
	helper.add_callback(Callbacks.REGISTER_CHARACTERS.MOD, register_characters,0)
	helper.add_callback(Callbacks.REGISTER_INTENTS.MOD, register_intents, 0)
	helper.add_callback(Callbacks.REGISTER_STATUSES.MOD, register_statuses)

func register_characters():
	CharacterRegistry.register(self, [ID + CHARACTER], load("res://mods/nimtie_mod/source/characters/character_data/nimtie_data.gd"))
	CharacterRegistry.get_data(ID + CHARACTER).set_flag("selectable")
	
func register_spells():
	SpellRegistry.register(self,SPELLS.values())

func register_intents():
	IntentRegistry.register(self, INTENTS.values(), load("res://mods/nimtie_mod/source/ui/intents/intent_data/nimtie_intent_data.gd"))

func register_statuses():
	StatusRegistry.register(self, STATUSES.values())
