/// How long we wait on a cycling airlock before giving up on that path
#define ENGINE_DRONE_CYCLE_WAIT (30 SECONDS)
/// How long before we ask the same airlock to cycle again
#define ENGINE_DRONE_CYCLE_ASK_AGAIN (40 SECONDS)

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
	initial_traits = list(TRAIT_NOFIRE, TRAIT_FLYING, TRAIT_RADIMMUNE, TRAIT_SHOCKIMMUNE, TRAIT_CYCLES_AIRLOCKS)
	/// Is Build switched on?
	var/building = FALSE
	/// Which engine to start in a singularity/tesla room, ENGINE_DRONE_PICK_SINGULARITY or ENGINE_DRONE_PICK_TESLA
	var/engine_pick
	/// Checklists for the engines found when Build was pressed
	var/list/checklists = list()
	/// Assoc list of radio message to the world.time we last said it
	var/list/reported = list()
	/// Have we finished the build? Fixes after that get reported on the radio
	var/build_finished = FALSE
	/// The items we're carrying
	var/list/carried = list()
	/// The machine we're towing, like a singularity generator
	var/obj/towed
	/// Are we cancelling our job? Cancelled jobs don't get reported as failures
	var/cancelling = FALSE
	/// Key of whoever last pressed Build, for the logs
	var/builder_key
	/// UID of the cycling airlock we last asked to open
	var/cycling_door_uid
	/// When we asked it
	var/cycling_since = 0

/mob/living/basic/bot/engine_drone/Destroy()
	QDEL_LIST_CONTENTS(checklists)
	drop_all_carried(drop_location())
	stop_towing()
	return ..()

/// Starts towing a machine along with us, through airlock chambers too
/mob/living/basic/bot/engine_drone/proc/start_towing(obj/thing)
	stop_towing()
	towed = thing
	thing.anchored = FALSE
	RegisterSignal(thing, COMSIG_PARENT_QDELETING, PROC_REF(stop_towing))

/// Stops towing
/mob/living/basic/bot/engine_drone/proc/stop_towing()
	SIGNAL_HANDLER
	if(towed)
		UnregisterSignal(towed, COMSIG_PARENT_QDELETING)
	towed = null

/mob/living/basic/bot/engine_drone/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	// Don't drag it along if we got teleported away
	if(towed && isturf(loc) && towed.z == z && get_dist(towed, loc) <= 2)
		towed.forceMove(loc)

/// Picks up an item to carry
/mob/living/basic/bot/engine_drone/proc/carry(obj/item/item)
	item.forceMove(src)
	carried += item
	update_appearance(UPDATE_OVERLAYS)

/// Returns the first carried item of item_type, or null if we have none
/mob/living/basic/bot/engine_drone/proc/carrying(item_type = /obj/item)
	for(var/obj/item/item as anything in carried)
		if(istype(item, item_type))
			return item
	return null

/// Moves the first carried item of item_type into new_loc, a turf or a machine, and returns it
/mob/living/basic/bot/engine_drone/proc/drop_carried(atom/new_loc, item_type = /obj/item)
	var/obj/item/item = carrying(item_type)
	item?.forceMove(new_loc)
	return item

/// Puts down everything we're carrying
/mob/living/basic/bot/engine_drone/proc/drop_all_carried(atom/new_loc)
	for(var/obj/item/item as anything in carried.Copy())
		item.forceMove(new_loc)

/// Takes things off our carried list when they leave us
/mob/living/basic/bot/engine_drone/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone in carried)
		carried -= gone
		update_appearance(UPDATE_OVERLAYS)

/// Takes deleted things off our carried list. Deleting something doesn't call Exited()
/mob/living/basic/bot/engine_drone/handle_atom_del(atom/deleting)
	. = ..()
	if(deleting in carried)
		carried -= deleting
		update_appearance(UPDATE_OVERLAYS)

/// Returns TRUE if our AI is skipping this for now after failing to reach or use it
/mob/living/basic/bot/engine_drone/proc/ignores(atom/thing)
	return LAZYACCESS(ai_controller?.blackboard[BB_TEMPORARY_IGNORE_LIST], thing)

/mob/living/basic/bot/engine_drone/update_overlays()
	. = ..()
	// Several items hang side by side under us
	var/shift = -1.5 * (length(carried) - 1)
	for(var/obj/item/item as anything in carried)
		var/mutable_appearance/held = mutable_appearance(item.icon, item.icon_state)
		held.pixel_x = round(shift)
		held.pixel_y = -8
		. += held
		shift += 3

/mob/living/basic/bot/engine_drone/Process_Spacemove(movement_dir, continuous_move)
	return TRUE

/// Bumping a bolted airlock with a cycle controller asks it to cycle, then we wait for it
/mob/living/basic/bot/engine_drone/Bump(atom/bumped)
	. = ..()
	var/obj/machinery/door/airlock/door = bumped
	if(!istype(door))
		return
	// Waiting on a door we can open doesn't count as being stuck
	if(!door.locked && !door.welded && door.arePowerSystemsOn() && door.check_access_list(access_card?.access))
		ai_controller?.consecutive_pathing_attempts = 0
		return
	if(!door.locked || !door.cycle_controller_uid)
		return
	if(door.UID() != cycling_door_uid || world.time > cycling_since + ENGINE_DRONE_CYCLE_ASK_AGAIN)
		cycling_door_uid = door.UID()
		cycling_since = world.time
		door.request_cycle(src)
	// The cycler takes a while to pump the chamber. That isn't being stuck either
	var/obj/machinery/airlock_controller/cycler = locateUID(door.cycle_controller_uid)
	if(world.time < cycling_since + ENGINE_DRONE_CYCLE_WAIT || (cycler && cycler.target_state != TARGET_NONE))
		ai_controller?.consecutive_pathing_attempts = 0

/// Handles our panel buttons. Pressing Build lends us the presser's access, same as a PDA summon
/mob/living/basic/bot/engine_drone/proc/press(control, mob/user)
	if(bot_access_flags & BOT_COVER_EMAGGED)
		return
	switch(control)
		if("build_engine")
			building = !building
			if(!building)
				stand_down()
				return
			if(user)
				var/list/lent_access = user.get_access()
				if(islist(lent_access))
					access_card.access |= lent_access
				builder_key = key_name(user)
				log_game("[key_name(user)] pressed Build on [src] at ([x],[y],[z]).")
			start_build()
		if(ENGINE_DRONE_PICK_SINGULARITY, ENGINE_DRONE_PICK_TESLA)
			engine_pick = engine_pick == control ? null : control

/// Finds the engines and starts building. Reports what we're building and any missing machines
/mob/living/basic/bot/engine_drone/proc/start_build()
	QDEL_LIST_CONTENTS(checklists)
	checklists = find_checklists()
	reported.Cut()
	build_finished = FALSE
	ai_controller?.clear_blackboard_key(BB_ENGINE_NEXT_CHECK)
	var/list/names = list()
	for(var/datum/engine_checklist/checklist as anything in checklists)
		if(!checklist.is_engine)
			continue
		names += checklist.name
		for(var/machine_name in checklist.missing_machines(src))
			report("[capitalize(checklist.name)]: I can't find any [machine_name] in the engine room.", once = TRUE)
	if(length(names))
		report("Starting the [english_list(names)].")

/// Stops working until Build is pressed again
/mob/living/basic/bot/engine_drone/proc/stand_down()
	cancelling = TRUE
	ai_controller?.cancel_actions()
	cancelling = FALSE
	stop_towing()
	drop_all_carried(drop_location())
	QDEL_LIST_CONTENTS(checklists)
	update_bot_mode(BOT_ENGINE_STOOD_DOWN)
	report("Standing down.")

/// Power off, PDA summons and emags cancel our job without it counting as a failure
/mob/living/basic/bot/engine_drone/bot_reset(bypass_ai_reset = FALSE)
	cancelling = TRUE
	. = ..()
	cancelling = FALSE

/// Returns TRUE if any job would use this item
/mob/living/basic/bot/engine_drone/proc/is_wanted(obj/item/item)
	for(var/datum/engine_checklist/checklist as anything in checklists)
		for(var/job_type in checklist.job_types)
			var/datum/engine_job/job = checklist.jobs[job_type]
			if(job.wants(src, item))
				return TRUE
	return FALSE

/// Puts down anything we're carrying that no job wants anymore
/mob/living/basic/bot/engine_drone/proc/drop_unwanted()
	for(var/obj/item/item as anything in carried.Copy())
		if(!is_wanted(item))
			item.forceMove(drop_location())

/// Returns checklists for the engines on our z-level, in work order. Empty if there's no engine
/mob/living/basic/bot/engine_drone/proc/find_checklists()
	var/list/found = list()
	var/engine_found = FALSE
	for(var/checklist_type in subtypesof(/datum/engine_checklist))
		var/datum/engine_checklist/checklist = new checklist_type
		if(checklist.present(src))
			found += checklist
			if(checklist.is_engine)
				engine_found = TRUE
		else
			qdel(checklist)
	// The SMES and solars only get done when there's an engine too
	if(!engine_found)
		QDEL_LIST_CONTENTS(found)
		return list()
	return sortTim(found, GLOBAL_PROC_REF(cmp_engine_checklist_order))

/// Returns TRUE if our z-level has a singularity/tesla room, for showing the picks on the panel
/mob/living/basic/bot/engine_drone/proc/has_singularity_room()
	var/datum/engine_checklist/singularity_room/sing_room = new
	. = sing_room.present(src)
	qdel(sing_room)

/// Says a message on the Engineering radio, at most once a minute (once per build if once is set)
/mob/living/basic/bot/engine_drone/proc/report(message, once = FALSE)
	if(bot_access_flags & BOT_COVER_EMAGGED)
		return
	if(reported[message] && (once || world.time < reported[message] + 1 MINUTES))
		return
	reported[message] = world.time
	speak(message, radio_channel)

/mob/living/basic/bot/engine_drone/ui_data(mob/user)
	var/list/data = ..()
	if(!(bot_access_flags & BOT_COVER_LOCKED) || issilicon(user))
		data["custom_controls"]["build_engine"] = building
		if(has_singularity_room())
			data["custom_controls"][ENGINE_DRONE_PICK_SINGULARITY] = engine_pick == ENGINE_DRONE_PICK_SINGULARITY
			data["custom_controls"][ENGINE_DRONE_PICK_TESLA] = engine_pick == ENGINE_DRONE_PICK_TESLA
	return data

/mob/living/basic/bot/engine_drone/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || (bot_access_flags & BOT_COVER_LOCKED && !issilicon(ui.user)))
		return
	press(action, ui.user)

/// Drops the build and waits for an engine to start running, then wrecks it
/mob/living/basic/bot/engine_drone/emag_effects(mob/user)
	building = FALSE
	build_finished = FALSE
	stop_towing()
	QDEL_LIST_CONTENTS(checklists)
	checklists = find_checklists()
	ai_controller?.clear_blackboard_key(BB_ENGINE_NEXT_CHECK)
	update_bot_mode(BOT_ENGINE_LURKING)
	message_admins("[user ? key_name_admin(user) : "Something"] emagged [src] at [ADMIN_VERBOSEJMP(src)]; it will sabotage the engine.")

/mob/living/basic/bot/engine_drone/get_emagged_message()
	return "You are a sabotaged engine drone! Wreck the station's engine!"

/mob/living/basic/bot/engine_drone/explode()
	new /obj/item/assembly/prox_sensor(drop_location())
	drop_all_carried(drop_location())
	return ..()

#undef ENGINE_DRONE_CYCLE_WAIT
#undef ENGINE_DRONE_CYCLE_ASK_AGAIN
