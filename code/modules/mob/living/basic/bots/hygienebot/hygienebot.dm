#define WASH_PERIOD 3 SECONDS

/mob/living/basic/bot/hygienebot
	name = "\improper Hygienebot"
	desc = "A flying cleaning robot, he'll chase down people who can't shower properly!"
	icon_state = "hygienebot"
	base_icon_state = "hygienebot"
	pass_flags = parent_type::pass_flags | PASSTABLE
	layer = ABOVE_MOB_LAYER
	density = FALSE
	health = 25
	maxHealth = 25
	path_image_color = "#80dae7"
	req_one_access = list(ACCESS_ROBOTICS, ACCESS_JANITOR)
	radio_channel = "Service"
	bot_type = HYGIENE_BOT
	initial_access = list(ACCESS_JANITOR)
	hackables = "cleaning service protocols"
	possessed_message = "You are a hygienebot! Clean the crew to the best of your ability!"
	ai_controller = /datum/ai_controller/basic_controller/bot/hygienebot

	/// are we currently washing someone?
	var/washing = FALSE
	/// Flags hygienebots use to decide how they should be acting.
	var/hygiene_mode_flags = HYGIENEBOT_SPEAK_MODE
	/// Visual overlay of the bot spraying water.
	var/static/mutable_appearance/water_overlay = mutable_appearance('icons/obj/aibots.dmi', "hygienebot-water")
	/// Visual overlay of the bot commiting warcrimes.
	var/static/mutable_appearance/fire_overlay = mutable_appearance('icons/obj/aibots.dmi', "hygienebot-fire")
	/// announcements we say when we find a target
	var/static/list/found_announcements = list(
		HYGIENEBOT_VOICED_STERILIZATION = 'sound/voice/hygienebot/hsterilization.ogg',
	)
	/// announcements we say when we find a target while emagged
	var/static/list/found_emagged_announcements = list(
		HYGIENEBOT_VOICED_ENHANCED = 'sound/voice/hygienebot/henhanced.ogg',
	)
	/// announcements we say when the target keeps moving away
	var/static/list/threat_announcements = list(
		HYGIENEBOT_VOICED_WHERE = 'sound/voice/hygienebot/hwhere.ogg',
		HYGIENEBOT_VOICED_SECURITY = 'sound/voice/hygienebot/hsecurity.ogg',
		HYGIENEBOT_VOICED_FINDME = 'sound/voice/hygienebot/hfindme.ogg',
		HYGIENEBOT_VOICED_SPECIAL = 'sound/voice/hygienebot/hspecial.ogg',
	)
	/// announcements we say after we have cleaned our target
	var/static/list/cleaned_announcements = list(
		HYGIENEBOT_VOICED_SCRUBADUB = 'sound/voice/hygienebot/hscrubadub.ogg',
		HYGIENEBOT_VOICED_CLEAN = 'sound/voice/hygienebot/hclean.ogg',
		HYGIENEBOT_VOICED_CONSCIENCE = 'sound/voice/hygienebot/hconscience.ogg',
		HYGIENEBOT_VOICED_BRAND_NEW = 'sound/voice/hygienebot/hbrandnew.ogg',
		HYGIENEBOT_VOICED_BALD = 'sound/voice/hygienebot/hbald.ogg',
		HYGIENEBOT_VOICED_MISTAKES = 'sound/voice/hygienebot/hmistakes.ogg',
	)
	/// announcements when we are idle
	var/static/list/idle_lines = list(
		HYGIENEBOT_VOICED_IDLESING = 'sound/voice/hygienebot/hidlesing.ogg',
		HYGIENEBOT_VOICED_DIRTY = 'sound/voice/hygienebot/hidledirty.ogg',
		HYGIENEBOT_VOICED_BEST = 'sound/voice/hygienebot/hidlebest.ogg',
		HYGIENEBOT_VOICED_REFRAIN = 'sound/voice/hygienebot/hidlerefrain.ogg',
	)
	/// announcements when we are emagged
	var/static/list/emagged_announcements = list(
		HYGIENEBOT_VOICED_TRIAL = 'sound/voice/hygienebot/htrial.ogg',
		HYGIENEBOT_VOICED_GERMS = 'sound/voice/hygienebot/hgerms.ogg',
	)
	/// announcements when we are emagged and the target keeps fleeing
	var/static/list/emagged_threat_announcements = list(
		HYGIENEBOT_VOICED_FLAMES = 'sound/voice/hygienebot/hflames.ogg',
		HYGIENEBOT_VOICED_PROP = 'sound/voice/hygienebot/hprop.ogg',
	)

/mob/living/basic/bot/hygienebot/Initialize(mapload)
	. = ..()
	update_appearance(UPDATE_ICON)

	generate_ai_speech()

	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/mob/living/basic/bot/hygienebot/explode()
	new /obj/effect/particle_effect/foam(get_turf(src))
	return ..()

/mob/living/basic/bot/hygienebot/generate_speak_list()
	var/static/list/finalized_speak_list = (found_announcements + found_emagged_announcements + threat_announcements + cleaned_announcements + emagged_announcements + emagged_threat_announcements)
	return finalized_speak_list

/mob/living/basic/bot/hygienebot/update_icon_state()
	. = ..()
	icon_state = "[base_icon_state][bot_mode_flags & BOT_MODE_ON ? "-on" : ""]"

/mob/living/basic/bot/hygienebot/update_overlays()
	. = ..()
	if(bot_mode_flags & BOT_MODE_ON)
		. += mutable_appearance(icon, "hygienebot-flame")

	if(!washing)
		return

	. += (bot_access_flags & BOT_COVER_EMAGGED) ? fire_overlay : water_overlay

/mob/living/basic/bot/hygienebot/proc/on_entered(datum/source, atom/movable/movable)
	SIGNAL_HANDLER
	if(!washing)
		return
	commence_wash(movable)

/mob/living/basic/bot/hygienebot/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	speed = -1 // Fast as fuck when emagged

/mob/living/basic/bot/hygienebot/melee_attack(atom/target, list/modifiers, ignore_cooldown)
	if(washing)
		return
	set_washing_mode(new_mode = TRUE)
	for(var/atom/to_wash in loc)
		commence_wash(to_wash)
	addtimer(CALLBACK(src, PROC_REF(set_washing_mode), FALSE), WASH_PERIOD)
	return COMPONENT_HOSTILE_NO_ATTACK

/mob/living/basic/bot/hygienebot/proc/set_washing_mode(new_mode)
	washing = new_mode
	update_appearance(UPDATE_OVERLAYS)

/mob/living/basic/bot/hygienebot/proc/commence_wash(mob/living/target)
	if(bot_access_flags & BOT_COVER_EMAGGED)
		target.adjust_fire_stacks(3)
		target.IgniteMob()
		return
	target.clean_blood(TRUE)
	target.water_act(15, COLD_WATER_TEMPERATURE, src)

/mob/living/basic/bot/hygienebot/on_bot_movement(atom/movable/source, atom/oldloc, dir, forced)
	if(!washing || !isturf(loc))
		return

	for(var/mob/living/carbon/human in loc)
		commence_wash(human)

// Variables sent to TGUI
/mob/living/basic/bot/hygienebot/ui_data(mob/user)
	var/list/data = ..()
	if(!(bot_access_flags & BOT_COVER_LOCKED) || issilicon(user))
		data["custom_controls"]["speaker"] = hygiene_mode_flags & HYGIENEBOT_SPEAK_MODE
		data["custom_controls"]["stationary_mode"] = hygiene_mode_flags & HYGIENEBOT_STATIONARY_MODE
	return data

// Actions received from TGUI
/mob/living/basic/bot/hygienebot/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/mob/user = ui.user
	if(. || !isliving(ui.user) || (bot_access_flags & BOT_COVER_LOCKED) && !issilicon(user))
		return
	switch(action)
		if("speaker")
			hygiene_mode_flags ^= HYGIENEBOT_SPEAK_MODE
		if("stationary_mode")
			hygiene_mode_flags ^= HYGIENEBOT_STATIONARY_MODE

/mob/living/basic/bot/hygienebot/proc/generate_ai_speech()
	if(isnull(ai_controller))
		return
	ai_controller.set_blackboard_key(BB_HYGIENEBOT_FOUND, found_announcements)
	ai_controller.set_blackboard_key(BB_HYGIENEBOT_FOUND_EMAGGED, found_emagged_announcements)
	ai_controller.set_blackboard_key(BB_HYGIENEBOT_WASHED, cleaned_announcements)
	ai_controller.set_blackboard_key(BB_HYGIENEBOT_CHASED_SPEECH, threat_announcements)
	ai_controller.set_blackboard_key(BB_HYGIENEBOT_CHASED_EMAGGED_SPEECH, emagged_threat_announcements)
	ai_controller.set_blackboard_key(BB_IDLE_SPEECH, idle_lines)
	ai_controller.set_blackboard_key(BB_EMAGGED_SPEECH, emagged_announcements)

/mob/living/basic/bot/hygienebot/autopatrol
	bot_mode_flags = BOT_MODE_ON | BOT_MODE_AUTOPATROL | BOT_MODE_REMOTE_ENABLED | BOT_MODE_CAN_BE_SAPIENT | BOT_MODE_ROUNDSTART_POSSESSION

#undef WASH_PERIOD
