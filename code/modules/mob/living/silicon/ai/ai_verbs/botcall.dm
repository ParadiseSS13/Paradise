/datum/ui_module/botcall
	name = "Access Robot Control"

	var/mob/living/silicon/ai/AI

/datum/ui_module/botcall/ui_state(mob/user)
	return GLOB.default_state

/datum/ui_module/botcall/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BotCall")
		ui.set_autoupdate(TRUE)
		ui.open()

/datum/ui_module/botcall/ui_data(mob/user)
	var/list/data = ..()
	var/list/bots = list()
	for(var/mob/living/basic/bot/basic_bot in GLOB.bots_list)
		if(is_ai_allowed(basic_bot.z) && takes_remote_orders(basic_bot))
			LAZYADDASSOCLIST(bots, basic_bot.bot_type, basic_bot.get_bot_data())
	// MULEbots are still the older kind of bot.
	for(var/mob/living/simple_animal/bot/old_bot in GLOB.bots_list)
		if(is_ai_allowed(old_bot.z) && takes_remote_orders(old_bot))
			LAZYADDASSOCLIST(bots, old_bot.bot_type, old_bot.get_bot_data())
	data["bots"] = bots
	return data

/// Returns TRUE if this bot listens to the robot control panel.
/datum/ui_module/botcall/proc/takes_remote_orders(mob/living/target)
	if(istype(target, /mob/living/basic/bot))
		var/mob/living/basic/bot/basic_bot = target
		return basic_bot.bot_mode_flags & BOT_MODE_REMOTE_ENABLED
	if(istype(target, /mob/living/simple_animal/bot))
		var/mob/living/simple_animal/bot/old_bot = target
		return !old_bot.remote_disabled
	return FALSE

/datum/ui_module/botcall/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	var/selected_UID = params["botref"]
	AI = usr
	var/mob/living/bot = locateUID(selected_UID)
	if(!takes_remote_orders(bot) || AI.control_disabled)
		return
	switch(action)
		if("interface")
			bot.attack_ai(usr)
		if("call")
			AI.Bot = bot
			AI.waypoint_mode = TRUE
			to_chat(AI, SPAN_NOTICE("Set your waypoint by clicking on a valid location free of obstructions."))
