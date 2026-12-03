/// Side work done alongside an engine. Sets up the engineering SMES units
/datum/engine_checklist/smes
	name = "SMES"
	order = 10
	is_engine = FALSE
	job_types = list(/datum/engine_job/smes_on)

/datum/engine_checklist/smes/present(mob/living/basic/bot/engine_drone/drone)
	return length(find_smes(drone.z))

/// Returns the working SMES units on level z in main engineering, the SMES room or an engine room
/datum/engine_checklist/smes/proc/find_smes(z)
	. = list()
	for(var/obj/machinery/power/smes/smes as anything in SSmachines.get_by_type(/obj/machinery/power/smes))
		var/area/smes_area = get_area(smes)
		if(smes.z != z || (smes.stat & BROKEN))
			continue
		if(smes_area.type == /area/station/engineering || istype(smes_area, /area/station/engineering/smes) || istype(smes_area, /area/station/engineering/engine))
			. += smes

/// Sets each SMES to full input with output on. Output goes to half of max if nobody set it
/datum/engine_job/smes_on
	name = "Setting the SMES"
	work_time = 1 SECONDS

/datum/engine_job/smes_on/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/smes/smes_checklist = checklist
	return smes_checklist.find_smes(drone.z)

/datum/engine_job/smes_on/is_done(obj/machinery/power/smes/target)
	return target.input_attempt && target.output_attempt && target.input_level == target.input_level_max && target.output_level > 0

/datum/engine_job/smes_on/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/smes/target)
	target.inputting(TRUE)
	target.outputting(TRUE)
	target.input_level = target.input_level_max
	if(!target.output_level)
		target.output_level = target.output_level_max / 2
	return TRUE

/// Side work done alongside an engine. Sets the solars to track the sun
/datum/engine_checklist/solars
	name = "solars"
	order = 90
	is_engine = FALSE
	job_types = list(/datum/engine_job/solar_track)

/datum/engine_checklist/solars/present(mob/living/basic/bot/engine_drone/drone)
	for(var/obj/machinery/power/solar_control/console as anything in SSsun.solars)
		if(console.z == drone.z)
			return TRUE
	return FALSE

/// Sets each solar console to auto tracking
/datum/engine_job/solar_track
	name = "Setting the solars to track the sun"
	work_time = 1 SECONDS

/// Powered solar consoles on the drone's z-level with a tracker wired in
/datum/engine_job/solar_track/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/power/solar_control/console as anything in SSsun.solars)
		if(console.z != drone.z || (console.stat & (BROKEN|NOPOWER)))
			continue
		if(console.connected_tracker || (locate(/obj/machinery/power/tracker) in console.powernet?.nodes))
			. += console

/datum/engine_job/solar_track/is_done(obj/machinery/power/solar_control/target)
	return target.track == TRACKER_AUTO && target.connected_tracker

/datum/engine_job/solar_track/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/solar_control/target)
	target.search_for_connected()
	target.track = TRACKER_AUTO
	if(!target.connected_tracker)
		return FALSE
	target.connected_tracker.modify_angle(SSsun.angle)
	target.set_panels(target.cdir)
	return TRUE
