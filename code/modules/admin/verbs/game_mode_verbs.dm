
USER_TOPIC_VERB(open_change_game_mode, R_ADMIN|R_SERVER, "Open Game Mode Panel")
	if(SSticker && SSticker.mode)
		tgui_alert(client, "The game has already started.")
		return
	var/holder_uid = client.holder.UID()
	var/dat = {"<!DOCTYPE html><b>What mode do you wish to play?</b><hr>"}
	for(var/mode in GLOB.configuration.gamemode.gamemodes)
		dat += {"<A href='byond://?src=[holder_uid];c_mode2=[mode]'>[GLOB.configuration.gamemode.gamemode_names[mode]]</A><br>"}
	dat += {"<A href='byond://?src=[holder_uid];c_mode2=secret'>Secret</A><br>"}
	dat += {"<A href='byond://?src=[holder_uid];c_mode2=random'>Random</A><br>"}
	dat += {"Now: [GLOB.master_mode]"}
	client << browse(dat, "window=c_mode")

USER_TOPIC_VERB(change_game_mode, R_ADMIN|R_SERVER, "Change Game Mode", game_mode)
	if(SSticker && SSticker.mode)
		tgui_alert(client, "The game has already started.")
		return
	GLOB.master_mode = game_mode
	log_admin("[key_name(client)] set the mode as [GLOB.master_mode].")
	message_admins(SPAN_NOTICE("[key_name_admin(client)] set the mode as [GLOB.master_mode]."), 1)
	to_chat(world, SPAN_BOLDNOTICE("The mode is now: [GLOB.master_mode]"))
	client.holder.Game() // updates the main game menu
	world.save_mode(GLOB.master_mode)
	SSuser_verbs.invoke_verb(client, /datum/user_verb/open_change_game_mode)

USER_TOPIC_VERB(open_secret_game_mode, R_ADMIN|R_SERVER, "Open Secret Game Mode Panel")
	if(SSticker && SSticker.mode)
		tgui_alert(client, "The game has already started.")
		return
	if(GLOB.master_mode != "secret")
		tgui_alert(client, "The game mode has to be secret!")
		return
	var/holder_uid = client.holder.UID()
	var/dat = {"<!DOCTYPE html><b>What game mode do you want to force secret to be? Use this if you want to change the game mode, but want the players to believe it's secret. This will only work if the current game mode is secret.</b><hr>"}
	for(var/mode in GLOB.configuration.gamemode.gamemodes)
		dat += {"<A href='byond://?src=[holder_uid];f_secret2=[mode]'>[GLOB.configuration.gamemode.gamemode_names[mode]]</A><br>"}
	dat += {"<A href='byond://?src=[holder_uid];f_secret2=secret'>Random (default)</A><br>"}
	dat += {"Now: [GLOB.secret_force_mode]"}
	client << browse(dat, "window=f_secret")

USER_TOPIC_VERB(force_secret_game_mode, R_ADMIN|R_SERVER, "Force Secret Game Mode", game_mode)
	if(SSticker && SSticker.mode)
		tgui_alert(client, "The game has already started.")
		return
	if(GLOB.master_mode != "secret")
		tgui_alert(client, "The game mode has to be secret!")
		return
	GLOB.secret_force_mode = game_mode
	log_admin("[key_name(client)] set the forced secret mode as [GLOB.secret_force_mode].")
	message_admins(SPAN_NOTICE("[key_name_admin(client)] set the forced secret mode as [GLOB.secret_force_mode]."), 1)
	client.holder.Game()
	SSuser_verbs.invoke_verb(client, /datum/user_verb/open_secret_game_mode)

USER_TOPIC_VERB(open_dynamic_rulesets, R_ADMIN|R_SERVER, "Open Dynamic Rulesets Panel")
	if(SSticker && SSticker.mode)
		tgui_alert(client, "The game has already started.")
		return
	if(GLOB.master_mode != "dynamic" && !(GLOB.master_mode == "secret" && GLOB.secret_force_mode == "dynamic"))
		tgui_alert(client, "The game mode has to be dynamic!")
		return
	var/holder_uid = client.holder.UID()
	var/dat = {"<!DOCTYPE html><b>Possible Rulesets:</b><hr>"}
	var/list/rulesets = subtypesof(/datum/ruleset) - typesof(/datum/ruleset/implied) - /datum/ruleset/team
	dat += {"Budget: <a href='byond://?src=[holder_uid];f_dynamic2=budget'>[isnull(GLOB.dynamic_forced_rulesets["budget"]) ? "Random" : GLOB.dynamic_forced_rulesets["budget"]]</a><hr>"}
	for(var/datum/ruleset/ruleset as anything in rulesets)
		dat += {"[ruleset.name]: <a href='byond://?src=[holder_uid];f_dynamic2=[ruleset.type]'>[GLOB.dynamic_forced_rulesets[ruleset] || DYNAMIC_RULESET_NORMAL]</a><br>"}
	client << browse(dat, "window=f_dynamic")

USER_TOPIC_VERB(force_dynamic_rulesets, R_ADMIN|R_SERVER, "Set Dynamic Ruleset", game_mode)
	if(SSticker && SSticker.mode)
		tgui_alert(client, "The game has already started.")
		return
	if(GLOB.master_mode != "dynamic" && !(GLOB.master_mode == "secret" && GLOB.secret_force_mode == "dynamic"))
		tgui_alert(client, "The game mode has to be dynamic!")
		return
	if(game_mode == "budget")
		var/budget = input(client, "Pick a budget for the dynamic gamemode (-1 to randomize)", "Gamemode Budget") as num|null
		if(isnull(budget))
			return
		if(budget < 0)
			GLOB.dynamic_forced_rulesets -= "budget"
			log_admin("[key_name(client)] set the ruleset budget to random.")
			message_admins(SPAN_NOTICE("[key_name_admin(client)] set the ruleset budget to random."))
		else
			GLOB.dynamic_forced_rulesets["budget"] = budget
			log_admin("[key_name(client)] set the ruleset budget to [budget]")
			message_admins(SPAN_NOTICE("[key_name_admin(client)] set the ruleset budget to [budget]."))

		SSuser_verbs.invoke_verb(client, /datum/user_verb/open_dynamic_rulesets)
		return

	var/datum/ruleset/ruleset = text2path(game_mode)
	if(!ispath(ruleset, /datum/ruleset))
		to_chat(client, SPAN_WARNING("Invalid ruleset: [game_mode]"))
		return
	switch(GLOB.dynamic_forced_rulesets[ruleset])
		if(DYNAMIC_RULESET_FORCED)
			log_admin("[key_name(client)] banned the [ruleset] ruleset.")
			message_admins(SPAN_NOTICE("[key_name_admin(client)] banned the [ruleset.name] ([ruleset.type]) ruleset."))
			GLOB.dynamic_forced_rulesets[ruleset] = DYNAMIC_RULESET_BANNED
		if(DYNAMIC_RULESET_BANNED)
			log_admin("[key_name(client)] set the [ruleset] ruleset to normal.")
			message_admins(SPAN_NOTICE("[key_name_admin(client)] set the [ruleset.name] ([ruleset.type]) ruleset to normal."))
			GLOB.dynamic_forced_rulesets[ruleset] = DYNAMIC_RULESET_NORMAL
		else // not set, and already at normal
			log_admin("[key_name(client)] forced the [ruleset] ruleset.")
			message_admins(SPAN_NOTICE("[key_name_admin(client)] forced the [ruleset.name] ([ruleset.type]) ruleset."))
			GLOB.dynamic_forced_rulesets[ruleset] = DYNAMIC_RULESET_FORCED

	SSuser_verbs.invoke_verb(client, /datum/user_verb/open_dynamic_rulesets)


