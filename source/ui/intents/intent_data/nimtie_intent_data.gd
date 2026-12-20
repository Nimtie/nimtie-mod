extends IntentData

func get_frame(_context: Dictionary) -> int:
	if id in NimtieMod.INTENT_FRAME:
		return NimtieMod.INTENT_FRAME[id]
	else:
		return 0

func get_scene_path() -> String:
	return "res://mods/nimtie_mod/source/ui/intents/nimtie_intent.tscn"
