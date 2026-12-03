/// How far from the crystal its loop and machines go
#define ENGINE_DRONE_SM_REACH 22
/// Crystal turf temperature that counts as trouble, in kelvin
#define ENGINE_DRONE_SM_HOT 5000

/// Supermatter: nitrogen on the loop, the loop running, the chamber's air moving, collectors loaded, then the emitters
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
		/datum/engine_job/collectors/supermatter,
		/datum/engine_job/emitters/supermatter,
	)
	trouble_job_types = list(/datum/engine_job/emitters_off/supermatter)
	sabotage_job_types = list(/datum/engine_job/sabotage_loop)
	reach = ENGINE_DRONE_SM_REACH
	/// The engine's crystal, found when the checklist is made
	var/obj/machinery/atmospherics/supermatter_crystal/engine_crystal

/datum/engine_checklist/supermatter/Destroy()
	engine_crystal = null
	return ..()

/datum/engine_checklist/supermatter/proc/crystal()
	return QDELETED(engine_crystal) ? null : engine_crystal

/// The station's engine crystal on the drone's level: the main engine, or a crystal in an engineering room
/datum/engine_checklist/supermatter/present(mob/living/basic/bot/engine_drone/drone)
	var/obj/machinery/atmospherics/supermatter_crystal/main_crystal = GLOB.main_supermatter_engine
	if(main_crystal?.z == drone.z)
		engine_crystal = main_crystal
		return TRUE
	for(var/obj/machinery/atmospherics/supermatter_crystal/crystal as anything in SSmachines.get_by_type(/obj/machinery/atmospherics/supermatter_crystal))
		if(crystal.z == drone.z && istype(get_area(crystal), /area/station/engineering))
			engine_crystal = crystal
			return TRUE
	return FALSE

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

/// Parks by the engine room's tank dispenser, out of the crystal's chamber
/datum/engine_checklist/supermatter/watch_spot()
	var/list/dispensers = in_reach(/obj/structure/dispenser)
	return length(dispensers) ? dispensers[1] : crystal()

/datum/engine_checklist/supermatter/scope_center()
	return crystal()

/// The crystal's room, main engineering, the engine rooms and the control rooms
/datum/engine_checklist/supermatter/in_engine_room(atom/thing)
	if(!..())
		return FALSE
	var/obj/machinery/atmospherics/supermatter_crystal/crystal = crystal()
	var/area/room = get_area(thing)
	return room == get_area(crystal) || room.type == /area/station/engineering || istype(room, /area/station/engineering/engine) || istype(room, /area/station/engineering/control) || istype(room, /area/station/engineering/controlroom)

/// The chamber's air alarm set so its vents push without a limit and its scrubbers siphon wide
/datum/engine_job/sm_chamber_air
	name = "Setting the chamber's air alarm"
	work_time = 2 SECONDS

/datum/engine_job/sm_chamber_air/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	var/obj/machinery/atmospherics/supermatter_crystal/crystal = sm.crystal()
	. = list()
	for(var/obj/machinery/alarm/alarm as anything in sm.in_reach(/obj/machinery/alarm))
		if(get_area(alarm) == get_area(crystal))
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

/datum/engine_job/collectors/supermatter/get_collectors(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	return sm.in_reach(/obj/machinery/power/rad_collector)

/datum/engine_job/collectors/supermatter/get_dispensers(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	return sm.in_reach(/obj/structure/dispenser)

/datum/engine_job/emitters/supermatter/get_emitters(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	return sm.in_reach(/obj/machinery/power/emitter)

/datum/engine_job/emitters_off/supermatter/get_emitters(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	return sm.in_reach(/obj/machinery/power/emitter)

#undef ENGINE_DRONE_SM_REACH
#undef ENGINE_DRONE_SM_HOT
