/obj/item/engine_drone_folded
	name = "folded power setup drone"
	desc = "A Power Setup Drone with its rotors folded in. Use it in hand to unfold it."
	icon = 'icons/obj/aibots.dmi'
	icon_state = "engine_drone0"
	new_attack_chain = TRUE

/obj/item/engine_drone_folded/activate_self(mob/user)
	if(..())
		return
	var/mob/living/basic/bot/engine_drone/drone = new(get_turf(user))
	user.visible_message(SPAN_NOTICE("[user] unfolds [drone]."), SPAN_NOTICE("You unfold [drone]. Unlock it with an engineering ID to use its panel."))
	qdel(src)

/// Lets a Power Setup Drone set up the main engine
/obj/item/engine_drone_chip
	name = "engine building chip"
	desc = "A chip full of engine blueprints. Put it in a Power Setup Drone and it can set up the station's main engine."
	icon = 'icons/obj/module.dmi'
	icon_state = "cyborg_upgrade"
	w_class = WEIGHT_CLASS_SMALL
	origin_tech = "engineering=4;programming=2"
	new_attack_chain = TRUE

/obj/item/engine_drone_chip/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	var/mob/living/basic/bot/engine_drone/drone = target
	if(!istype(drone))
		return ..()
	if(drone.has_chip)
		to_chat(user, SPAN_WARNING("[drone] already has an engine building chip!"))
		return ITEM_INTERACT_COMPLETE
	if(drone.bot_access_flags & BOT_COVER_LOCKED)
		to_chat(user, SPAN_WARNING("Unlock [drone] with an engineering ID first!"))
		return ITEM_INTERACT_COMPLETE
	drone.has_chip = TRUE
	user.visible_message(SPAN_NOTICE("[user] slots [src] into [drone]."), SPAN_NOTICE("You slot [src] into [drone]. It can build the main engine now."))
	playsound(drone, 'sound/machines/click.ogg', 50, TRUE)
	// Already building? Then it starts over with the engine added
	if(drone.building)
		drone.start_build()
	qdel(src)
	return ITEM_INTERACT_COMPLETE
