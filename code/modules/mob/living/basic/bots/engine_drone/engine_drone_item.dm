/obj/item/engine_drone_folded
	name = "folded engine building drone"
	desc = "An Engine Building Drone with its rotors folded in. Use it in hand to unfold it."
	icon = 'icons/obj/aibots.dmi'
	icon_state = "engine_drone0"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/engine_drone_folded/activate_self(mob/user)
	if(..())
		return
	var/mob/living/basic/bot/engine_drone/drone = new(get_turf(user))
	user.visible_message(SPAN_NOTICE("[user] unfolds [drone]."), SPAN_NOTICE("You unfold [drone]. Unlock it with an engineering ID to use its panel."))
	qdel(src)
