/// How far from the crystal to look for its machines
#define ENGINE_DRONE_SM_REACH 22
/// Crystal tile temperature (in K) that counts as trouble
#define ENGINE_DRONE_SM_HOT 5000

/// Supermatter setup, from the cooling loop to the emitters and shutters
/datum/engine_checklist/supermatter
	name = "supermatter"
	order = 20
	job_types = list(
		/datum/engine_job/loop_canisters,
		/datum/engine_job/loop_pumps,
		/datum/engine_job/loop_bypasses,
		/datum/engine_job/loop_filters,
		/datum/engine_job/loop_freezers,
		/datum/engine_job/sm_chamber_air,
		/datum/engine_job/collectors,
		/datum/engine_job/emitters,
		/datum/engine_job/spare_generator,
		/datum/engine_job/spare_generator_fuel,
		/datum/engine_job/room_shutters,
	)
	trouble_job_types = list(/datum/engine_job/emitters_off)
	sabotage_job_types = list(/datum/engine_job/sabotage_loop)
	reach = ENGINE_DRONE_SM_REACH
	/// The engine's supermatter crystal
	var/obj/machinery/atmospherics/supermatter_crystal/engine_crystal

/datum/engine_checklist/supermatter/Destroy()
	engine_crystal = null
	return ..()

/// Returns the engine's crystal, or null if it's gone
/datum/engine_checklist/supermatter/proc/crystal()
	return QDELETED(engine_crystal) ? null : engine_crystal

/// Uses the main engine crystal, or failing that any crystal in engineering on the drone's z-level
/datum/engine_checklist/supermatter/present(mob/living/basic/bot/engine_drone/drone)
	var/obj/machinery/atmospherics/supermatter_crystal/main_crystal = GLOB.main_supermatter_engine
	if(main_crystal?.z == drone.z)
		engine_crystal = main_crystal
		track_center(engine_crystal)
		return TRUE
	for(var/obj/machinery/atmospherics/supermatter_crystal/crystal as anything in SSmachines.get_by_type(/obj/machinery/atmospherics/supermatter_crystal))
		if(crystal.z == drone.z && istype(get_area(crystal), /area/station/engineering))
			engine_crystal = crystal
			track_center(engine_crystal)
			return TRUE
	return FALSE

/datum/engine_checklist/supermatter/forget_center()
	engine_crystal = null

/datum/engine_checklist/supermatter/running()
	var/obj/machinery/atmospherics/supermatter_crystal/crystal = crystal()
	return crystal?.has_been_powered && crystal.power > 0

/datum/engine_checklist/supermatter/in_trouble()
	var/obj/machinery/atmospherics/supermatter_crystal/crystal = crystal()
	if(!crystal)
		return null
	if(crystal.damage > 0)
		return "the crystal is taking damage"
	var/turf/crystal_turf = get_turf(crystal)
	var/datum/gas_mixture/air = crystal_turf.get_readonly_air()
	if(air?.temperature() > ENGINE_DRONE_SM_HOT)
		return "the crystal is too hot"
	return null

/// Reports when the emitters are on but have no power to fire
/datum/engine_checklist/supermatter/report_stall(mob/living/basic/bot/engine_drone/drone)
	if(running())
		return
	var/datum/engine_job/emitters/emitters = jobs[/datum/engine_job/emitters]
	emitters.report_no_power(drone)

/// Waits by the engine room's tank dispenser, outside the crystal's chamber
/datum/engine_checklist/supermatter/watch_spot()
	var/list/dispensers = in_reach(/obj/structure/dispenser)
	return length(dispensers) ? dispensers[1] : crystal()

/datum/engine_checklist/supermatter/scope_center()
	return crystal()

/// The crystal's own room, main engineering, and the engine and control rooms
/datum/engine_checklist/supermatter/in_engine_room(atom/thing)
	if(!..())
		return FALSE
	var/area/room = get_area(thing)
	if(room == get_area(crystal()) || room.type == /area/station/engineering)
		return TRUE
	return istype(room, /area/station/engineering/engine) || istype(room, /area/station/engineering/control) || istype(room, /area/station/engineering/controlroom)

/// Sets the chamber's air alarm to vents on with no pressure limit and scrubbers on siphon
/datum/engine_job/sm_chamber_air
	name = "Setting the chamber's air alarm"

/datum/engine_job/sm_chamber_air/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	var/area/chamber = get_area(sm.crystal())
	. = list()
	for(var/obj/machinery/alarm/alarm as anything in sm.in_reach(/obj/machinery/alarm))
		if(get_area(alarm) == chamber)
			. += alarm

/datum/engine_job/sm_chamber_air/is_done(obj/machinery/alarm/target)
	if(target.mode != AALARM_MODE_CUSTOM || (target.stat & (NOPOWER|BROKEN)))
		return FALSE
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in target.alarm_area.vents)
		if(!vent.on || !vent.releasing || vent.pressure_checks)
			return FALSE
	for(var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber as anything in target.alarm_area.scrubbers)
		if(!scrubber.on || scrubber.scrubbing || !scrubber.widenet)
			return FALSE
	return TRUE

/datum/engine_job/sm_chamber_air/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/alarm/target)
	// Custom mode stops the alarm from resetting the vents and scrubbers
	target.mode = AALARM_MODE_CUSTOM
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in target.alarm_area.vents)
		vent.on = TRUE
		vent.releasing = TRUE
		vent.pressure_checks = 0
		vent.update_icon(UPDATE_ICON_STATE)
	for(var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber as anything in target.alarm_area.scrubbers)
		scrubber.on = TRUE
		scrubber.scrubbing = FALSE
		scrubber.widenet = TRUE
		scrubber.update_icon(UPDATE_ICON_STATE)
	return TRUE

/// Keeps a spare PACMAN out of the crystal's chamber
/datum/engine_checklist/supermatter/spare_spot_allowed(turf/spot)
	return ..() && get_area(spot) != get_area(crystal())

/// Keeps the spare PACMAN's cable out of the crystal's chamber
/datum/engine_checklist/supermatter/spare_route_allowed(turf/spot)
	return ..() && get_area(spot) != get_area(crystal())

#undef ENGINE_DRONE_SM_REACH
#undef ENGINE_DRONE_SM_HOT
