USER_VERB(secret_remove_internal_clothing, R_SERVER|R_EVENT, "Remove Internal Clothing", "Deletes every jumpsuit in the world.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Remove 'internal' clothing")
	for(var/obj/item/clothing/under/O in world)
		qdel(O)
	log_secret_used(client, "sec_clothes", announce = TRUE)

USER_VERB(secret_remove_all_clothing, R_SERVER|R_EVENT, "Remove All Clothing", "Deletes every piece of clothing in the world.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Remove ALL clothing")
	for(var/obj/item/clothing/O in world)
		qdel(O)
	log_secret_used(client, "sec_all_clothes", announce = TRUE)

USER_VERB(secret_remove_firesuits_grilles, R_SERVER|R_EVENT, "Remove Firesuits And Grilles", "Deletes every firesuit and grille in the world.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Remove firesuits, grilles, and pods")
	for(var/obj/item/clothing/suit/fire/O in world)
		qdel(O)
	for(var/obj/structure/grille/O in world)
		qdel(O)
	log_secret_used(client, "sec_classic1")

USER_VERB(secret_monkeyize_all, R_SERVER|R_EVENT, "Monkeyize All Humans", "Turns every human into a monkey.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Monkeyize All Humans")
	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		INVOKE_ASYNC(H, TYPE_PROC_REF(/mob/living/carbon/human, monkeyize))
	log_secret_used(client, "monkey", announce = TRUE)

USER_VERB(secret_send_deathsquad, R_SERVER|R_EVENT, "Send Deathsquad", "Sends the Deathsquad.", VERB_CATEGORY_HIDDEN)
	if(client.send_deathsquad())
		SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Send Team - Deathsquad")
	log_secret_used(client, "deathsquad")

USER_VERB(secret_send_syndie_strike_team, R_SERVER|R_EVENT, "Send Syndicate Strike Team", "Sends a Syndicate Strike Team.", VERB_CATEGORY_HIDDEN)
	if(client.syndicate_strike_team())
		SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Send Team - Syndie Strike Team")
	log_secret_used(client, "striketeam_syndicate")

USER_VERB(secret_send_sit, R_SERVER|R_EVENT, "Send Syndicate Infiltration Team", "Sends a Syndicate Infiltration Team.", VERB_CATEGORY_HIDDEN)
	if(client.syndicate_infiltration_team())
		SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Send Team - Syndicate Infiltration Team")
	log_secret_used(client, "infiltrators_syndicate")

USER_VERB(secret_send_gimmick_team, R_SERVER|R_EVENT, "Send Gimmick Team", "Spawns a group of players in the specified outfit at your location.", VERB_CATEGORY_HIDDEN)
	if(client.gimmick_team())
		SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Send Team - Gimmick Team")
	log_secret_used(client, "gimmickteam")

USER_VERB(secret_triple_ai, R_SERVER|R_EVENT, "Create AI Triumvirate", "Toggles triple AI mode. Must be used in the lobby.", VERB_CATEGORY_HIDDEN)
	client.triple_ai()
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Triple AI")
	log_secret_used(client, "tripleAI")

USER_VERB(secret_power_all_areas, R_SERVER|R_EVENT, "Make All Areas Powered", "Powers and/or repairs every APC.", VERB_CATEGORY_HIDDEN)
	switch(alert(client, "What Would You Like to Do?", "Make All Areas Powered", "Power all APCs", "Repair all APCs", "Repair and Power APCs"))
		if("Power all APCs")
			power_restore(TRUE, 0)
			SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Power all APCs")
			log_and_message_admins(SPAN_NOTICE("[key_name_admin(client)] powered all APCs"), 1)
		if("Repair all APCs")
			power_restore(TRUE, 1)
			SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Repair all APCs")
			log_and_message_admins(SPAN_NOTICE("[key_name_admin(client)] repaired all APCs"), 1)
		if("Repair and Power APCs")
			power_restore(TRUE, 2)
			SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Repair and Power all APCs")
			log_and_message_admins(SPAN_NOTICE("[key_name_admin(client)] repaired and powered all APCs"), 1)
	log_secret_used(client, "power")

USER_VERB(secret_unpower_all_areas, R_SERVER|R_EVENT, "Make All Areas Unpowered", "Depowers or shorts out every APC.", VERB_CATEGORY_HIDDEN)
	if(alert(client, "What Would You Like to Do?", "Make All Areas Unpowered", "Depower all APCs", "Short out APCs") == "Depower all APCs")
		depower_apcs()
		SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Depower all APCs")
		log_and_message_admins(SPAN_NOTICE("[key_name_admin(client)] made all areas unpowered"), 1)
	else
		power_failure(TRUE, 100)
		SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Short out APCs")
		log_and_message_admins(SPAN_NOTICE("[key_name_admin(client)] has shorted APCs"), 1)
	log_secret_used(client, "unpower")

USER_VERB(secret_power_all_smes, R_SERVER|R_EVENT, "Power All SMES", "Fully charges every SMES.", VERB_CATEGORY_HIDDEN)
	power_restore_quick()
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Power All SMESs")
	log_and_message_admins(SPAN_NOTICE("[key_name(client)] made all SMESs powered"), 1)
	log_secret_used(client, "quickpower")

USER_VERB(secret_prison_warp, R_SERVER|R_EVENT, "Warp All Players To Prison", "Strips and teleports every station crewmember to the prison.", VERB_CATEGORY_HIDDEN)
	if(SSticker.current_state < GAME_STATE_PLAYING)
		alert(client, "The game hasn't started yet!")
		return
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Prison Warp")
	message_admins(SPAN_NOTICE("[key_name_admin(client)] teleported all players to the prison station."), 1)
	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		var/turf/loc = find_loc(H)
		// don't warp them if they aren't ready or are already there
		if(!is_station_level(loc.z) || GLOB.prisonwarped.Find(H))
			continue
		H.Paralyse(10 SECONDS)
		var/security = FALSE
		if(H.wear_id)
			var/obj/item/card/id/id = H.get_idcard()
			if(ACCESS_SECURITY in id.access)
				security = TRUE
		if(!security)
			// strip their stuff before they teleport into a cell :downs:
			for(var/obj/item/W in H)
				H.drop_item_to_ground(W)
				if(H.client)
					H.client.screen -= W
				if(W)
					W.loc = H.loc
					W.dropped(H)
					W.layer = initial(W.layer)
					W.plane = initial(W.plane)
			// teleport person to cell
			H.loc = pick(GLOB.prisonwarp)
			H.equip_to_slot_or_del(new /obj/item/clothing/under/color/orange(H), ITEM_SLOT_JUMPSUIT)
			H.equip_to_slot_or_del(new /obj/item/clothing/shoes/orange(H), ITEM_SLOT_SHOES)
		else
			// teleport security person
			H.loc = pick(GLOB.prisonsecuritywarp)
		GLOB.prisonwarped += H
	log_secret_used(client, "prisonwarp")

USER_VERB(secret_traitor_all, R_SERVER|R_EVENT, "Everyone Is The Traitor", "Makes every eligible crewmember a traitor.", VERB_CATEGORY_HIDDEN)
	if(SSticker.current_state < GAME_STATE_PLAYING)
		alert(client, "The game hasn't started yet!")
		return
	if(!confirm_secret(client))
		return
	var/custom_objective_expl
	if(alert(client, "Do you want to add a custom objective?", "Confirmation", "Yes", "No") == "Yes")
		custom_objective_expl = sanitize(copytext_char(input(client, "Enter an objective"), 1, MAX_MESSAGE_LEN))
		if(!custom_objective_expl)
			return

	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(H.stat == DEAD || !H.client || !H.mind)
			continue
		if(is_special_character(H))
			continue
		if(jobban_isbanned(H, ROLE_TRAITOR) || jobban_isbanned(H, ROLE_SYNDICATE))
			continue
		var/datum/antagonist/traitor/T = new()
		if(custom_objective_expl)
			T.give_objectives = FALSE
			var/datum/objective/custom_objective = new()
			custom_objective.explanation_text = custom_objective_expl
			custom_objective.needs_target = FALSE
			T.add_antag_objective(custom_objective, custom_objective_expl)

		H.mind.add_antag_datum(T)

	for(var/mob/living/silicon/A in GLOB.player_list)
		A.mind.add_antag_datum(/datum/antagonist/traitor)

	message_admins(SPAN_NOTICE("[key_name_admin(client)] used everyone is a traitor secret.[custom_objective_expl ? " Objective is [custom_objective_expl]" : ""]"), 1)
	log_admin("[key_name(client)] used everyone is a traitor secret.[custom_objective_expl ? " Objective is [custom_objective_expl]" : ""]")
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Traitor All[custom_objective_expl ? " ([custom_objective_expl])" : ""]")
	log_secret_used(client, "traitor_all")

USER_VERB(secret_set_bomb_cap, R_SERVER, "Set Bomb Cap", "Changes the maximum explosion size.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Bomb Cap")

	var/new_bomb_cap = input(client, "What would you like the new bomb cap to be. (entered as the light damage range (the 3rd number in common (1,2,3) notation)) Must be between 4 and 128)", "New Bomb Cap", GLOB.configuration.general.bomb_cap) as num|null
	if(new_bomb_cap < 4)
		return
	if(new_bomb_cap > 128)
		new_bomb_cap = 128

	GLOB.configuration.general.bomb_cap = new_bomb_cap

	message_admins(SPAN_BOLDANNOUNCEOOC("[key_name_admin(client)] changed the bomb cap to [GLOB.configuration.general.bomb_cap / 4], [GLOB.configuration.general.bomb_cap / 2], [GLOB.configuration.general.bomb_cap]"))
	log_admin("[key_name(client)] changed the bomb cap to [GLOB.configuration.general.bomb_cap / 4], [GLOB.configuration.general.bomb_cap / 2], [GLOB.configuration.general.bomb_cap]")
	log_secret_used(client, "togglebombcap")

/proc/secret_ghost_mode_loop(mob/user)
	var/static/list/excluded_area_names = list("Space", "Engine Walls", "Chemical Lab Test Chamber", "Escape Shuttle", "Arrival Area", "Arrival Shuttle", "start area", "Engine Combustion Chamber")
	var/static/list/spooky_messages = list(
		"You shudder as if cold...",
		"You feel something gliding across your back...",
		"Your eyes twitch, you feel like something you can't see is here...",
		"You notice something moving out of the corner of your eye, but nothing is there...",
	)
	//knock yourself out to stop the ghosts
	while(!user.stat)
		for(var/mob/M in GLOB.player_list)
			if(M.stat == DEAD || !prob(25))
				continue
			var/area/affected_area = get_area(M)
			if(!affected_area?.powernet || (affected_area.name in excluded_area_names))
				continue
			affected_area.powernet.set_power_channel(PW_CHANNEL_LIGHTING, FALSE)
			addtimer(CALLBACK(affected_area.powernet, TYPE_PROC_REF(/datum/local_powernet, set_power_channel), PW_CHANNEL_LIGHTING, TRUE), rand(55, 185))
			M.show_message(SPAN_NOTICE(pick(spooky_messages)), 1)
			for(var/obj/W in orange(5, M))
				if(prob(25) && !W.anchored)
					step_rand(W)
		sleep(rand(100, 1000))
	for(var/mob/M in GLOB.player_list)
		if(M.stat != DEAD)
			M.show_message(SPAN_NOTICE("The chilling wind suddenly stops..."), 1)

USER_VERB(secret_ghost_mode, R_SERVER|R_EVENT, "Ghost Mode", "Spookily flickers lights near players until you are knocked out.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Flicker Lights")
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(secret_ghost_mode_loop), client.mob)
	log_secret_used(client, "flicklights")

USER_VERB(secret_break_all_lights, R_SERVER|R_EVENT, "Break All Lights", "Breaks every light on the server.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Black Out")
	message_admins("[key_name_admin(client)] broke all lights", 1)
	for(var/obj/machinery/light/L in SSmachines.get_by_type(/obj/machinery/light))
		L.break_light_tube()
	log_secret_used(client, "blackout")

USER_VERB(secret_fix_all_lights, R_SERVER|R_EVENT, "Fix All Lights", "Repairs every light on the server.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Fix All Lights")
	message_admins("[key_name_admin(client)] fixed all lights", 1)
	for(var/obj/machinery/light/L in SSmachines.get_by_type(/obj/machinery/light))
		L.fix()
		L.switchcount = 0
	log_secret_used(client, "whiteout")

USER_VERB(secret_floor_lava, R_SERVER|R_EVENT, "The Floor Is Lava", "Turns the floor into real, harmful lava.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Lava Floor")
	SSweather.run_weather(/datum/weather/floor_is_lava)
	message_admins("[key_name_admin(client)] made the floor lava")
	log_secret_used(client, "floorlava")

USER_VERB(secret_fake_lava, R_SERVER|R_EVENT, "The Floor Is Fake Lava", "Covers the floor in harmless, aesthetic lava.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Lava Floor Fake")
	SSweather.run_weather(/datum/weather/floor_is_lava/fake)
	message_admins("[key_name_admin(client)] made aesthetic lava on the floor")
	log_secret_used(client, "fakelava")

USER_VERB(secret_ash_storm, R_SERVER|R_EVENT, "Weather - Ash Storm", "Starts an ash storm on the mining level.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Weather Ash Storm")
	SSweather.run_weather(/datum/weather/ash_storm)
	message_admins("[key_name_admin(client)] spawned an ash storm on the mining level")
	log_secret_used(client, "weatherashstorm")

USER_VERB(secret_stupify, R_SERVER|R_EVENT, "Make All Players Stupid", "Gives every human player brain damage.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Mass Braindamage")
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		to_chat(H, SPAN_DANGER("You suddenly feel stupid."))
		H.setBrainLoss(60)
	message_admins("[key_name_admin(client)] made everybody stupid")
	log_secret_used(client, "stupify")

USER_VERB(secret_fake_guns, R_SERVER|R_EVENT, "Make All Items Look Like Guns", "Makes every item look like a revolver.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Fake Guns")
	for(var/obj/item/W in world)
		if(isclothing(W) || istype(W, /obj/item/card/id) || istype(W, /obj/item/disk) || istype(W, /obj/item/tank))
			continue
		W.icon = 'icons/obj/guns/projectile.dmi'
		W.icon_state = "revolver_bright"
		W.worn_icon_state = "gun"
		W.inhand_icon_state = "gun"
		W.lefthand_file = 'icons/mob/inhands/guns_lefthand.dmi'
		W.righthand_file = 'icons/mob/inhands/guns_righthand.dmi'
	message_admins("[key_name_admin(client)] made every item look like a gun")
	log_secret_used(client, "fakeguns")

// nyaa~
USER_VERB(secret_animes_mode, R_SERVER|R_EVENT, "Japanese Animes Mode", "Turns every jumpsuit into a schoolgirl outfit.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Chinese Cartoons")
	for(var/obj/item/clothing/under/W in world)
		W.icon_state = /obj/item/clothing/under/dress/schoolgirl::icon_state
		W.worn_icon = /obj/item/clothing/under/dress/schoolgirl::worn_icon
		W.sprite_sheets = /obj/item/clothing/under/dress/schoolgirl::sprite_sheets
		W.worn_icon_state = /obj/item/clothing/under/dress/schoolgirl::worn_icon_state
		W.inhand_icon_state = /obj/item/clothing/under/dress/schoolgirl::inhand_icon_state
	message_admins("[key_name_admin(client)] activated Japanese Animes mode")
	SEND_SOUND(world, sound('sound/AI/animes.ogg'))
	log_secret_used(client, "schoolgirl")

// SCRAW
USER_VERB(secret_egalitarian_station, R_SERVER|R_EVENT, "Egalitarian Station Mode", "Removes access requirements from most station airlocks.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Egalitarian Station")
	for(var/obj/machinery/door/airlock/W in GLOB.airlocks)
		if(is_station_level(W.z) && !istype(get_area(W), /area/station/command/bridge) && !istype(get_area(W), /area/station/public) && !istype(get_area(W), /area/station/security/prison))
			W.req_access = list()
	message_admins("[key_name_admin(client)] activated Egalitarian Station mode")
	GLOB.minor_announcement.Announce("Centcomm airlock control override activated. Please take this time to get acquainted with your coworkers.", new_sound = 'sound/AI/commandreport.ogg')
	log_secret_used(client, "eagles")

USER_VERB(secret_only_one, R_SERVER|R_EVENT, "There Can Only Be One", "Starts a Highlander round.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Only One")
	client.only_one()
	log_secret_used(client, "onlyone")

USER_VERB(secret_only_me, R_SERVER|R_EVENT, "There Can Only Be Me", "Starts an 'only me' round.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Only Me")
	client.only_me()
	log_secret_used(client, "onlyme")

USER_VERB(secret_only_one_team, R_SERVER|R_EVENT, "Dodgeball TDM", "Starts a team dodgeball deathmatch.", VERB_CATEGORY_HIDDEN)
	if(!confirm_secret(client))
		return
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Only One Team")
	client.only_one_team()
	log_secret_used(client, "onlyoneteam")

USER_VERB(secret_roll_dice, R_SERVER|R_EVENT, "Roll The Dice", "Rolls dice, optionally telling the whole server.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Roll The Dice")
	client.roll_dices()
	log_secret_used(client, "rolldice")

/proc/secret_survivor_probability(client/user)
	switch(alert(user, "Do you want this to create survivors antagonists?", null, "No Antags", "Some Antags", "All Antags!"))
		if("Some Antags")
			return 25
		if("All Antags!")
			return 100
	return 0

USER_VERB(secret_summon_guns, R_SERVER|R_EVENT, "Summon Guns", "Gives every crewmember a gun.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Summon Guns")
	rightandwrong(SUMMON_GUNS, client.mob, secret_survivor_probability(client))
	log_secret_used(client, "guns")

USER_VERB(secret_summon_magic, R_SERVER|R_EVENT, "Summon Magic", "Gives every crewmember a magical item.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Summon Magic")
	rightandwrong(SUMMON_MAGIC, client.mob, secret_survivor_probability(client))
	log_secret_used(client, "magic")

USER_VERB(secret_thunderdome_reset, R_SERVER|R_EVENT, "Reset Thunderdome", "Resets the Thunderdome to its default state.", VERB_CATEGORY_HIDDEN)
	var/delete_mobs = alert(client, "Clear all mobs?", "Confirm", "Yes", "No", "Cancel")
	if(delete_mobs == "Cancel")
		return

	var/area/thunderdome = locate(/area/tdome/arena)
	if(delete_mobs == "Yes")
		for(var/mob/living/mob in thunderdome)
			qdel(mob) // Clear mobs
	for(var/obj/obj in thunderdome)
		if(!istype(obj, /obj/machinery/camera))
			qdel(obj) // Clear objects

	var/area/template = locate(/area/tdome/arena_source)
	template.copy_contents_to(thunderdome)

	log_admin("[key_name(client)] reset the thunderdome to default with delete_mobs==[delete_mobs].", 1)
	message_admins(SPAN_ADMINNOTICE("[key_name_admin(client)] reset the thunderdome to default with delete_mobs==[delete_mobs]."))
	log_secret_used(client, "tdomereset")

USER_VERB(secret_thunderdome_start, R_SERVER|R_EVENT, "Start Thunderdome Match", "Starts a Thunderdome match with ghost volunteers.", VERB_CATEGORY_HIDDEN)
	if(alert(client, "Start a Thunderdome match?", "Confirm", "Yes", "No") != "Yes")
		return
	client.holder.makeThunderdomeTeams()
	log_secret_used(client, "tdomestart")

USER_VERB(secret_set_security_level, R_SERVER|R_EVENT, "Set Security Level", "Changes the station security level.", VERB_CATEGORY_HIDDEN, level_number)
	if(isnull(level_number))
		var/list/levels = list()
		for(var/level_name in SSsecurity_level.available_levels)
			var/datum/security_level/level = SSsecurity_level.available_levels[level_name]
			levels[level.name] = level.number_level
		var/choice = tgui_input_list(client, "Select the new security level.", "Set Security Level", levels)
		if(!choice)
			return
		level_number = levels[choice]
	SSsecurity_level.set_level(level_number)
	message_admins(SPAN_NOTICE("[key_name_admin(client)] change security level to [SSsecurity_level.number_level_to_text(level_number)]."))
	log_secret_used(client, "securitylevel")

USER_VERB(secret_move_mining_shuttle, R_SERVER|R_EVENT, "Move Mining Shuttle", "Moves the mining shuttle.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Send Mining Shuttle")
	if(!SSshuttle.toggleShuttle("mining", "mining_home", "mining_away"))
		message_admins("[key_name_admin(client)] moved mining shuttle")
		log_admin("[key_name(client)] moved the mining shuttle")
	log_secret_used(client, "moveminingshuttle")

USER_VERB(secret_move_labor_shuttle, R_SERVER|R_EVENT, "Move Labor Shuttle", "Moves the labor camp shuttle.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Send Labor Shuttle")
	if(!SSshuttle.toggleShuttle("laborcamp", "laborcamp_home", "laborcamp_away"))
		message_admins("[key_name_admin(client)] moved labor shuttle")
		log_admin("[key_name(client)] moved the labor shuttle")
	log_secret_used(client, "movelaborshuttle")

USER_VERB(secret_move_ferry, R_SERVER|R_EVENT, "Move Ferry", "Moves the CentComm ferry.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Send CentComm Ferry")
	if(!SSshuttle.toggleShuttle("ferry", "ferry_home", "ferry_away"))
		message_admins("[key_name_admin(client)] moved the centcom ferry")
		log_admin("[key_name(client)] moved the centcom ferry")
	log_secret_used(client, "moveferry")

USER_VERB(secret_move_gamma_armory, R_SERVER|R_EVENT, "Move Gamma Armory", "Sends the gamma armory shuttle.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Send Gamma Armory")
	message_admins("[key_name_admin(client)] moved the gamma armory")
	log_admin("[key_name(client)] moved the gamma armory")
	move_gamma_ship()
	log_secret_used(client, "gammashuttle")

USER_VERB(secret_nuclear_overload, R_SERVER|R_EVENT, "Disable Fission Reactor Safeties", "Overloads the station's fission reactor.", VERB_CATEGORY_HIDDEN)
	SSblackbox.record_feedback("tally", "admin_secrets_fun_used", 1, "Disable Fission Reactor Safeties")
	message_admins("[key_name_admin(client)] disabled reactor safeties")
	log_admin("[key_name(client)] disabled reactor safeties")
	if(GLOB.main_fission_reactor)
		INVOKE_ASYNC(GLOB.main_fission_reactor, TYPE_PROC_REF(/obj/machinery/atmospherics/fission_reactor, overload_reactor))
	else
		log_admin("An admin attempted to override fission reactor safeties, but no reactor was found!")
	log_secret_used(client, "nuclear_overload")

USER_VERB(secret_list_signalers, R_ADMIN, "Show Last Signalers", "Lists the most recent remote signaler uses.", VERB_CATEGORY_HIDDEN)
	var/dat = "<b>Showing last [length(GLOB.lastsignalers)] signalers.</b><hr>"
	for(var/sig in GLOB.lastsignalers)
		dat += "[sig]<BR>"
	client << browse(dat, "window=lastsignalers;size=800x500")
	log_secret_used(client, "list_signalers")

USER_VERB(secret_list_law_changes, R_ADMIN, "Show Last Law Changes", "Lists the most recent silicon law changes.", VERB_CATEGORY_HIDDEN)
	var/dat = "<b>Showing last [length(GLOB.lawchanges)] law changes.</b><hr>"
	for(var/sig in GLOB.lawchanges)
		dat += "[sig]<BR>"
	client << browse(dat, "window=lawchanges;size=800x500")
	log_secret_used(client, "list_lawchanges")

USER_VERB(secret_show_game_mode, R_ADMIN, "Show Game Mode", "Shows the current game mode.", VERB_CATEGORY_HIDDEN)
	if(SSticker.current_state < GAME_STATE_PLAYING)
		alert(client, "The game hasn't started yet!")
	else if(SSticker.mode)
		alert(client, "The game mode is [SSticker.mode.name]")
	else
		alert(client, "For some reason there's a ticker, but not a game mode")
	log_secret_used(client, "showgm")

USER_VERB(secret_show_crew_manifest, R_ADMIN, "Show Crew Manifest", "Lists every player-controlled human and their assignment.", VERB_CATEGORY_HIDDEN)
	var/dat = "<b>Showing Crew Manifest.</b><hr>"
	dat += "<table cellspacing=5><tr><th>Name</th><th>Position</th></tr>"
	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		if(H.ckey)
			dat += "<tr><td>[H.name]</td><td>[H.get_assignment()]</td></tr>"
	dat += "</table>"
	client << browse(dat, "window=manifest;size=440x410")
	log_secret_used(client, "manifest")

USER_VERB(secret_show_code_phrases, R_ADMIN, "Show Code Phrases", "Shows the syndicate code phrases and responses.", VERB_CATEGORY_HIDDEN)
	to_chat(client, "<b>Code Phrases:</b> [SPAN_CODEPHRASES("[GLOB.syndicate_code_phrase]")]")
	to_chat(client, "<b>Code Responses:</b> [SPAN_CODERESPONSES("[GLOB.syndicate_code_response]")]")
	log_secret_used(client, "view_codewords")

USER_VERB(secret_list_dna, R_ADMIN, "List DNA", "Lists the blood DNA and blood type of every player-controlled human.", VERB_CATEGORY_HIDDEN)
	var/dat = "<b>Showing DNA from blood.</b><hr>"
	dat += "<table cellspacing=5><tr><th>Name</th><th>DNA</th><th>Blood Type</th></tr>"
	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		if(H.dna && H.ckey)
			dat += "<tr><td>[H]</td><td>[H.dna.unique_enzymes]</td><td>[H.dna.blood_type]</td></tr>"
	dat += "</table>"
	client << browse(dat, "window=DNA;size=440x410")
	log_secret_used(client, "DNA")

USER_VERB(secret_list_fingerprints, R_ADMIN, "List Fingerprints", "Lists the fingerprints of every player-controlled human.", VERB_CATEGORY_HIDDEN)
	var/dat = "<b>Showing Fingerprints.</b><hr>"
	dat += "<table cellspacing=5><tr><th>Name</th><th>Fingerprints</th></tr>"
	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		if(!H.ckey)
			continue
		if(!H.dna)
			dat += "<tr><td>[H]</td><td>H.dna = null</td></tr>"
		else if(!H.dna.uni_identity)
			dat += "<tr><td>[H]</td><td>H.dna.uni_identity = null</td></tr>"
		else
			dat += "<tr><td>[H]</td><td>[md5(H.dna.uni_identity)]</td></tr>"
	dat += "</table>"
	client << browse(dat, "window=fingerprints;size=440x410")
	log_secret_used(client, "fingerprints")

USER_VERB(secret_set_night_shift, R_ADMIN, "Set Night Shift Mode", "Forces night shift on or off, or returns it to automatic.", VERB_CATEGORY_HIDDEN)
	var/val = alert(client, "What do you want to set night shift to? This will override the automatic system until set to automatic again.", "Night Shift", "On", "Off", "Automatic")
	switch(val)
		if("Automatic")
			if(GLOB.configuration.general.enable_night_shifts)
				SSnightshift.can_fire = TRUE
				SSnightshift.fire()
			else
				SSnightshift.update_nightshift(FALSE, TRUE)
			to_chat(client, SPAN_NOTICE("Night shift set to automatic."))
		if("On")
			SSnightshift.can_fire = FALSE
			SSnightshift.update_nightshift(TRUE, FALSE)
			to_chat(client, SPAN_NOTICE("Night shift forced on."))
		if("Off")
			SSnightshift.can_fire = FALSE
			SSnightshift.update_nightshift(FALSE, FALSE)
			to_chat(client, SPAN_NOTICE("Night shift forced off."))
	log_secret_used(client, "night_shift_set")

USER_VERB(secret_admin_log, R_ADMIN, "Admin Log", "Shows the log of admin actions.", VERB_CATEGORY_HIDDEN)
	var/dat = "<b>Admin Log<hr></b>"
	for(var/l in GLOB.admin_log)
		dat += "<li>[l]</li>"
	if(!length(GLOB.admin_log))
		dat += "No-one has done anything this round!"
	client << browse(dat, "window=admin_log")

USER_VERB(secret_maint_access_brig, R_ADMIN, "Maint Access Brig", "Changes all maintenance doors to brig access only.", VERB_CATEGORY_HIDDEN)
	for(var/obj/machinery/door/airlock/maintenance/M in GLOB.airlocks)
		if(ACCESS_MAINT_TUNNELS in M.req_access)
			M.req_access = list(ACCESS_BRIG)
	message_admins("[key_name_admin(client)] made all maint doors brig access-only.")

USER_VERB(secret_maint_access_engiebrig, R_ADMIN, "Maint Access Engie-Brig", "Changes all maintenance doors to engineering/brig access only.", VERB_CATEGORY_HIDDEN)
	for(var/obj/machinery/door/airlock/maintenance/M in GLOB.airlocks)
		if(ACCESS_MAINT_TUNNELS in M.req_access)
			M.req_access = list()
			M.req_one_access = list(ACCESS_BRIG, ACCESS_ENGINE)
	message_admins("[key_name_admin(client)] made all maint doors engineering and brig access-only.")

USER_VERB(secret_infinite_sec, R_ADMIN, "Remove Security Officer Cap", "Removes the cap on security officer slots.", VERB_CATEGORY_HIDDEN)
	var/datum/job/J = SSjobs.GetJob("Security Officer")
	if(!J)
		return
	J.total_positions = -1
	J.spawn_positions = -1
	message_admins("[key_name_admin(client)] has removed the cap on security officers.")
