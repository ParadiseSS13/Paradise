/// Power target the drone runs the reactor at, in percent: under 65%, where rod wear climbs; rods last ~4.5 hours here
#define ENGINE_DRONE_FISSION_POWER 60
/// Reactor gas that shows the loop is delivering, in moles: it starts with ~62 and the loop keeps it near 500-800
#define ENGINE_DRONE_FISSION_GAS 300
/// Share of the overheat threshold the reactor must stay under
#define ENGINE_DRONE_FISSION_SAFE 0.9
/// Time between power steps, so the temperature can follow
#define ENGINE_DRONE_FISSION_STEP_WAIT (30 SECONDS)

/// Fission reactor: rods in, the cooling loop running and full of nitrogen, then the power target stepped up
/datum/engine_checklist/fission
	name = "fission reactor"
	order = 40
	reach = 12
	job_types = list(
		/datum/engine_job/fission_rods,
		/datum/engine_job/loop_canisters,
		/datum/engine_job/loop_pumps,
		/datum/engine_job/loop_bypasses,
		/datum/engine_job/loop_filters,
		/datum/engine_job/loop_freezers,
		/datum/engine_job/fission_bridge_valves,
		/datum/engine_job/fission_charge,
		/datum/engine_job/fission_power_up,
	)
	trouble_job_types = list(/datum/engine_job/fission_power_down)
	sabotage_job_types = list(/datum/engine_job/fission_max_power, /datum/engine_job/sabotage_loop)
	/// The station's reactor
	var/obj/machinery/atmospherics/fission_reactor/reactor

/datum/engine_checklist/fission/Destroy()
	reactor = null
	return ..()

/datum/engine_checklist/fission/present(mob/living/basic/bot/engine_drone/drone)
	var/obj/machinery/atmospherics/fission_reactor/main_reactor = GLOB.main_fission_reactor
	if(QDELETED(main_reactor) || main_reactor.z != drone.z)
		return FALSE
	reactor = main_reactor
	return TRUE

/datum/engine_checklist/fission/scope_center()
	return QDELETED(reactor) ? null : reactor

/// Only the reactor's own room
/datum/engine_checklist/fission/in_engine_room(atom/thing)
	return ..() && get_area(thing) == get_area(reactor)

/datum/engine_checklist/fission/running()
	return reactor && !reactor.offline && !reactor.starting_up

/// The reactor's gas temperature against its overheat threshold
/datum/engine_checklist/fission/proc/too_hot()
	return reactor.air_contents.temperature() >= reactor.heat_damage_threshold * ENGINE_DRONE_FISSION_SAFE

/datum/engine_checklist/fission/in_trouble()
	if(!reactor)
		return null
	if(reactor.damage > 0)
		return "the reactor is taking damage"
	if(too_hot())
		return "the reactor is too hot"
	return null

/datum/engine_checklist/fission/watch_spot()
	return reactor

/// Each chamber loaded and lowered: heavy water where a chamber touches three others, uranium in the corners
/datum/engine_job/fission_rods
	name = "Loading the reactor's rods"
	work_time = 3 SECONDS

/// The rod a chamber gets; heavy water needs nothing and starts the chain, uranium needs a moderator beside it
/datum/engine_job/fission_rods/proc/wanted_rod(obj/machinery/atmospherics/reactor_chamber/chamber)
	return length(chamber.neighbors) >= 3 ? /obj/item/nuclear_rod/moderator/heavy_water : /obj/item/nuclear_rod/fuel/uranium_238

/datum/engine_job/fission_rods/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/fission/fission = checklist
	. = list()
	for(var/obj/machinery/atmospherics/reactor_chamber/chamber as anything in checklist.in_reach(/obj/machinery/atmospherics/reactor_chamber))
		if(chamber.linked_reactor == fission.reactor)
			. += chamber

/// A chamber wanting the rod the drone carries, else a loose rod for the next empty chamber
/datum/engine_job/fission_rods/find_target(mob/living/basic/bot/engine_drone/drone)
	var/obj/machinery/atmospherics/reactor_chamber/next_chamber = ..()
	if(!next_chamber)
		return
	var/list/ignored = drone.ai_controller?.blackboard[BB_TEMPORARY_IGNORE_LIST]
	if(istype(drone.carried, /obj/item/nuclear_rod))
		for(var/obj/machinery/atmospherics/reactor_chamber/chamber as anything in get_candidates(drone))
			if(!is_done(chamber) && !LAZYACCESS(ignored, chamber) && istype(drone.carried, wanted_rod(chamber)))
				return chamber
		return null
	var/wanted = wanted_rod(next_chamber)
	for(var/obj/item/nuclear_rod/rod as anything in checklist.in_reach(/obj/item/nuclear_rod))
		if(istype(rod, wanted) && isturf(rod.loc) && !LAZYACCESS(ignored, rod))
			return rod
	return null

/datum/engine_job/fission_rods/is_done(atom/target)
	var/obj/machinery/atmospherics/reactor_chamber/chamber = target
	return istype(chamber) && chamber.held_rod && chamber.chamber_state == CHAMBER_DOWN

/datum/engine_job/fission_rods/do_work(mob/living/basic/bot/engine_drone/drone, atom/target)
	if(istype(target, /obj/item/nuclear_rod))
		if(drone.carried || !isturf(target.loc))
			return FALSE
		drone.carry(target)
		return TRUE
	var/obj/machinery/atmospherics/reactor_chamber/chamber = target
	if(!istype(drone.carried, /obj/item/nuclear_rod) || chamber.held_rod || chamber.chamber_state != CHAMBER_DOWN)
		return FALSE
	chamber.held_rod = drone.drop_carried(chamber)
	chamber.investigate_log("[drone] loaded [chamber.held_rod] into [chamber].", INVESTIGATE_REACTOR)
	chamber.update_icon(UPDATE_OVERLAYS)
	chamber.lower(FALSE)
	return TRUE

/datum/engine_job/fission_rods/work_done(mob/living/basic/bot/engine_drone/drone, atom/target)
	if(istype(target, /obj/item/nuclear_rod))
		return drone.carried == target
	return is_done(target)

/// The hot/cold loop bridge valves opened, which close the reactor's loop on Omega
/datum/engine_job/fission_bridge_valves
	name = "Opening the loop's bridge valve"
	work_time = 1 SECONDS

/datum/engine_job/fission_bridge_valves/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/atmospherics/binary/valve/valve as anything in checklist.in_reach(/obj/machinery/atmospherics/binary/valve))
		if(findtext(lowertext(valve.name), "bridge"))
			. += valve

/datum/engine_job/fission_bridge_valves/is_done(obj/machinery/atmospherics/binary/valve/target)
	return target.open

/datum/engine_job/fission_bridge_valves/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/binary/valve/target)
	target.open()
	return TRUE

/// Waits for the loop to fill the reactor with nitrogen
/datum/engine_job/fission_charge
	name = "Filling the reactor with nitrogen"

/datum/engine_job/fission_charge/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/fission/fission = checklist
	return fission.reactor ? list(fission.reactor) : list()

/// Nothing for the drone to do here but wait
/datum/engine_job/fission_charge/find_target(mob/living/basic/bot/engine_drone/drone)
	return null

/datum/engine_job/fission_charge/is_done(obj/machinery/atmospherics/fission_reactor/target)
	return target.air_contents.total_moles() >= ENGINE_DRONE_FISSION_GAS

/// The power target stepped up while the reactor stays cool and every loaded chamber is working
/datum/engine_job/fission_power_up
	name = "Raising the reactor's power"
	risky = TRUE
	work_time = 1 SECONDS
	/// When the drone last stepped the power
	var/last_step = 0

/datum/engine_job/fission_power_up/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/fission/fission = checklist
	return fission.reactor ? list(fission.reactor) : list()

/datum/engine_job/fission_power_up/find_target(mob/living/basic/bot/engine_drone/drone)
	. = ..()
	if(!. || world.time < last_step + ENGINE_DRONE_FISSION_STEP_WAIT)
		return null
	var/datum/engine_checklist/fission/fission = checklist
	if(fission.too_hot())
		return null
	var/datum/engine_job/fission_rods/rods = fission.jobs[/datum/engine_job/fission_rods]
	for(var/obj/machinery/atmospherics/reactor_chamber/chamber as anything in rods.get_candidates(drone))
		if(chamber.held_rod && !chamber.operational)
			return null

/datum/engine_job/fission_power_up/is_done(obj/machinery/atmospherics/fission_reactor/target)
	return target.desired_power >= ENGINE_DRONE_FISSION_POWER

/datum/engine_job/fission_power_up/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	target.desired_power = target.desired_power < 20 ? 20 : min(target.desired_power + 10, ENGINE_DRONE_FISSION_POWER)
	target.investigate_log("power target set to [target.desired_power]% by [drone].", INVESTIGATE_REACTOR)
	last_step = world.time
	return TRUE

/datum/engine_job/fission_power_up/work_done(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	return TRUE

/// In trouble: the power target stepped down
/datum/engine_job/fission_power_down
	name = "Lowering the reactor's power"
	work_time = 1 SECONDS
	/// When the drone last stepped the power down
	var/last_step = 0

/datum/engine_job/fission_power_down/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/fission/fission = checklist
	return fission.reactor ? list(fission.reactor) : list()

/datum/engine_job/fission_power_down/find_target(mob/living/basic/bot/engine_drone/drone)
	. = ..()
	if(world.time < last_step + ENGINE_DRONE_FISSION_STEP_WAIT)
		return null

/datum/engine_job/fission_power_down/is_done(obj/machinery/atmospherics/fission_reactor/target)
	return target.desired_power <= 0

/datum/engine_job/fission_power_down/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	target.desired_power = max(target.desired_power - 20, 0)
	target.investigate_log("power target lowered to [target.desired_power]% by [drone].", INVESTIGATE_REACTOR)
	last_step = world.time
	drone.report("Fission reactor in trouble ([checklist.in_trouble() || "cooling down"]): power down to [target.desired_power]%.")
	return TRUE

/datum/engine_job/fission_power_down/work_done(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	return TRUE

/// Sabotage: the power target all the way up
/datum/engine_job/fission_max_power
	name = "Raising the reactor's power"
	work_time = 1 SECONDS

/datum/engine_job/fission_max_power/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/fission/fission = checklist
	return fission.reactor ? list(fission.reactor) : list()

/datum/engine_job/fission_max_power/is_done(obj/machinery/atmospherics/fission_reactor/target)
	return target.desired_power >= 100

/datum/engine_job/fission_max_power/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	target.desired_power = 100
	target.investigate_log("power target set to 100% by emagged [drone].", INVESTIGATE_REACTOR)
	return TRUE

#undef ENGINE_DRONE_FISSION_POWER
#undef ENGINE_DRONE_FISSION_GAS
#undef ENGINE_DRONE_FISSION_SAFE
#undef ENGINE_DRONE_FISSION_STEP_WAIT
