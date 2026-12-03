/mob/living/basic/bot/engine_drone
	name = "\improper Engine Building Drone"
	desc = "A hovering engineering drone. Press Build on its panel and it sets up the station's engine."
	icon_state = "engine_drone0"
	base_icon_state = "engine_drone"
	health = 35
	maxHealth = 35
	light_color = "#ffd36b"
	path_image_color = "#ffd36b"
	req_one_access = list(ACCESS_ENGINE)
	radio_channel = "Engineering"
	initial_access = list(ACCESS_EVA, ACCESS_ENGINE, ACCESS_ENGINE_EQUIP, ACCESS_TECH_STORAGE, ACCESS_MAINT_TUNNELS, ACCESS_EXTERNAL_AIRLOCKS, ACCESS_ENGINEERING_GENERAL, ACCESS_ATMOSPHERICS)
	hackables = "engine safety protocols"
	ai_controller = /datum/ai_controller/basic_controller/bot/engine_drone
	mode = BOT_ENGINE_WAITING
	initial_traits = list(TRAIT_NOFIRE, TRAIT_FLYING, TRAIT_RADIMMUNE, TRAIT_SHOCKIMMUNE)
	/// Whether Build Engine is switched on
	var/building = FALSE
	/// Which engine to start in a singularity/tesla room: null, "singularity" or "tesla"
	var/engine_pick
	/// Checklists of the engines found when Build was pressed
	var/list/checklists = list()
	/// Radio message to the world.time it last went out, so a repeat waits a minute
	var/list/reported = list()

/mob/living/basic/bot/engine_drone/Destroy()
	QDEL_LIST_CONTENTS(checklists)
	return ..()

/mob/living/basic/bot/engine_drone/Process_Spacemove(movement_dir, continuous_move)
	return TRUE

/// Handles a panel toggle; Build also lends the drone the presser's access, as a PDA summon does
/mob/living/basic/bot/engine_drone/proc/press(control, mob/user)
	switch(control)
		if("build_engine")
			building = !building
			if(building)
				if(user)
					access_card.access |= user.get_access()
				QDEL_LIST_CONTENTS(checklists)
				checklists = find_checklists()
				reported.Cut()
				ai_controller?.clear_blackboard_key(BB_ENGINE_NEXT_CHECK)
		if("singularity", "tesla")
			engine_pick = engine_pick == control ? null : control

/// Checklists of every engine on the drone's level, in the order they are worked on
/mob/living/basic/bot/engine_drone/proc/find_checklists()
	var/list/found = list()
	for(var/checklist_type in subtypesof(/datum/engine_checklist))
		var/datum/engine_checklist/checklist = new checklist_type
		if(checklist.present(src))
			found += checklist
		else
			qdel(checklist)
	return sortTim(found, GLOBAL_PROC_REF(cmp_engine_checklist_order))

/// Says a message on the Engineering radio unless it went out in the last minute, or ever since Build if once
/mob/living/basic/bot/engine_drone/proc/report(message, once = FALSE)
	if(reported[message] && (once || world.time < reported[message] + 1 MINUTES))
		return
	reported[message] = world.time
	speak(message, radio_channel)

/mob/living/basic/bot/engine_drone/ui_data(mob/user)
	var/list/data = ..()
	if(!(bot_access_flags & BOT_COVER_LOCKED) || issilicon(user))
		data["custom_controls"]["build_engine"] = building
		data["custom_controls"]["singularity"] = engine_pick == "singularity"
		data["custom_controls"]["tesla"] = engine_pick == "tesla"
	return data

/mob/living/basic/bot/engine_drone/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || (bot_access_flags & BOT_COVER_LOCKED && !issilicon(ui.user)))
		return
	press(action, ui.user)

/mob/living/basic/bot/engine_drone/explode()
	new /obj/item/assembly/prox_sensor(drop_location())
	return ..()
