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
	mode = BOT_ENGINE_WAITING
	initial_traits = list(TRAIT_NOFIRE, TRAIT_FLYING, TRAIT_RADIMMUNE, TRAIT_SHOCKIMMUNE)
	/// Whether Build Engine is switched on
	var/building = FALSE
	/// Which engine to start in a singularity/tesla room: null, "singularity" or "tesla"
	var/engine_pick

/mob/living/basic/bot/engine_drone/Process_Spacemove(movement_dir, continuous_move)
	return TRUE

/// Handles a panel toggle
/mob/living/basic/bot/engine_drone/proc/press(control)
	switch(control)
		if("build_engine")
			building = !building
		if("singularity", "tesla")
			engine_pick = engine_pick == control ? null : control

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
	press(action)

/mob/living/basic/bot/engine_drone/explode()
	new /obj/item/assembly/prox_sensor(drop_location())
	return ..()
