/// Power target (in %) the drone runs the reactor at. Rods wear out a lot faster above 65%
#define ENGINE_DRONE_FISSION_POWER 60
/// How long after the reactor last took damage it still counts as in trouble
#define ENGINE_DRONE_FISSION_DAMAGE_WAIT (30 SECONDS)
/// Reactor gas moles that mean the loop has filled it. It starts at ~62 and sits around 500-800 when running
#define ENGINE_DRONE_FISSION_GAS 300
/// Fraction of the overheat temperature the reactor is allowed to reach
#define ENGINE_DRONE_FISSION_SAFE 0.9
/// How long to wait between power steps for the temperature to catch up
#define ENGINE_DRONE_FISSION_STEP_WAIT (30 SECONDS)

/// Fission reactor setup. Loads the rods, fills the loop with nitrogen and raises the power slowly
/datum/engine_checklist/fission
	name = "fission reactor"
	order = 25
	reach = 12
	job_types = list(
		/datum/engine_job/fission_rods,
		/datum/engine_job/loop_canisters,
		/datum/engine_job/loop_pumps,
		/datum/engine_job/loop_bypasses,
		/datum/engine_job/loop_filters,
		/datum/engine_job/loop_freezers,
		/datum/engine_job/fission_bridge_valves,
		/datum/engine_job/fission_reactor/charge,
		/datum/engine_job/fission_reactor/power_up,
	)
	trouble_job_types = list(/datum/engine_job/fission_reactor/power_down)
	sabotage_job_types = list(/datum/engine_job/fission_reactor/max_power, /datum/engine_job/sabotage_loop)
	/// The station's reactor
	var/obj/machinery/atmospherics/fission_reactor/reactor
	/// The reactor's damage when in_trouble() last looked
	var/last_damage = 0
	/// When in_trouble() last saw the damage go up
	var/damaged_at = -INFINITY
	/// Reactor gas moles last time they went up
	var/charge_moles = 0
	/// When the reactor's gas last went up
	var/charge_still_since

/datum/engine_checklist/fission/Destroy()
	reactor = null
	return ..()

/datum/engine_checklist/fission/present(mob/living/basic/bot/engine_drone/drone)
	var/obj/machinery/atmospherics/fission_reactor/main_reactor = GLOB.main_fission_reactor
	if(QDELETED(main_reactor) || main_reactor.z != drone.z)
		return FALSE
	reactor = main_reactor
	// Damage from before we got here isn't trouble
	last_damage = reactor.damage
	track_center(reactor)
	return TRUE

/datum/engine_checklist/fission/forget_center()
	reactor = null

/// Reports when the reactor still needs nitrogen and the canisters in its room are empty
/datum/engine_checklist/fission/report_stall(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_job/charge = jobs[/datum/engine_job/fission_reactor/charge]
	if(!charge.has_work(drone))
		return
	// Gas takes a while to travel round the loop. Wait until it stops rising for a minute
	var/moles = reactor.air_contents.total_moles()
	if(isnull(charge_still_since) || moles > charge_moles + 1)
		charge_moles = moles
		charge_still_since = world.time
		return
	if(world.time < charge_still_since + 1 MINUTES)
		return
	var/canister_gas = 0
	for(var/obj/machinery/atmospherics/portable/canister/canister as anything in in_reach(/obj/machinery/atmospherics/portable/canister))
		canister_gas += canister.air_contents.total_moles()
	if(canister_gas < ENGINE_DRONE_FISSION_GAS)
		drone.report("Fission reactor needs more nitrogen: the reactor room's canisters are empty.", once = TRUE)

/datum/engine_checklist/fission/scope_center()
	return QDELETED(reactor) ? null : reactor

/// Only the reactor's own room
/datum/engine_checklist/fission/in_engine_room(atom/thing)
	return ..() && get_area(thing) == get_area(reactor)

/datum/engine_checklist/fission/running()
	return reactor && !reactor.offline && !reactor.starting_up

/// Returns TRUE if the reactor is close to its overheat temperature
/datum/engine_checklist/fission/proc/too_hot()
	if(!reactor)
		return FALSE
	return reactor.air_contents.temperature() >= reactor.heat_damage_threshold * ENGINE_DRONE_FISSION_SAFE

/datum/engine_checklist/fission/in_trouble()
	if(!reactor)
		return
	// Damage never heals by itself. Only count it as trouble while it's still going up
	if(reactor.damage > last_damage)
		damaged_at = world.time
	last_damage = reactor.damage
	if(world.time < damaged_at + ENGINE_DRONE_FISSION_DAMAGE_WAIT)
		return "the reactor is taking damage"
	if(too_hot())
		return "the reactor is too hot"

/datum/engine_checklist/fission/watch_spot()
	return reactor

/// Loads and lowers every reactor chamber
/datum/engine_job/fission_rods
	name = "Loading the reactor's rods"
	work_time = 3 SECONDS
	required_machines = "reactor chambers"

/// Returns the rod type for a chamber. Heavy water goes where a chamber touches three others, uranium elsewhere
/datum/engine_job/fission_rods/proc/wanted_rod(obj/machinery/atmospherics/reactor_chamber/chamber)
	return length(chamber.neighbors) >= 3 ? /obj/item/nuclear_rod/moderator/heavy_water : /obj/item/nuclear_rod/fuel/uranium_238

/datum/engine_job/fission_rods/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/fission/fission = checklist
	. = list()
	for(var/obj/machinery/atmospherics/reactor_chamber/chamber as anything in checklist.in_reach(/obj/machinery/atmospherics/reactor_chamber))
		if(chamber.linked_reactor == fission.reactor)
			. += chamber

/datum/engine_job/fission_rods/is_done(obj/machinery/atmospherics/reactor_chamber/target)
	return target.held_rod && target.chamber_state == CHAMBER_DOWN

/// Needs a rod fetched unless we carry the right kind already
/datum/engine_job/fission_rods/needs_fetch(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/reactor_chamber/target)
	return !drone.carrying(wanted_rod(target))

/// Returns a loose rod in the reactor room of the kind this chamber wants
/datum/engine_job/fission_rods/find_source(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/reactor_chamber/target)
	if(length(drone.carried))
		return
	var/obj/item/nuclear_rod/wanted = wanted_rod(target)
	var/any_rods = FALSE
	for(var/obj/item/nuclear_rod/rod as anything in checklist.in_reach(/obj/item/nuclear_rod))
		if(!istype(rod, wanted) || !isturf(rod.loc))
			continue
		any_rods = TRUE
		if(!drone.ignores(rod))
			return rod
	if(!any_rods)
		drone.report("Fission reactor: no [initial(wanted.name)] left in the reactor room to load.", once = TRUE)

/datum/engine_job/fission_rods/is_source(atom/thing)
	return istype(thing, /obj/item/nuclear_rod)

/// Picks the rod up off the floor
/datum/engine_job/fission_rods/fetch(mob/living/basic/bot/engine_drone/drone, obj/item/nuclear_rod/source)
	if(length(drone.carried) || !isturf(source.loc))
		return FALSE
	drone.carry(source)
	return TRUE

/datum/engine_job/fission_rods/wants(mob/living/basic/bot/engine_drone/drone, obj/item/item)
	if(!istype(item, /obj/item/nuclear_rod))
		return FALSE
	for(var/obj/machinery/atmospherics/reactor_chamber/chamber as anything in get_candidates(drone))
		if(!is_done(chamber) && istype(item, wanted_rod(chamber)))
			return TRUE
	return FALSE

/datum/engine_job/fission_rods/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/reactor_chamber/target)
	if(!drone.carrying(/obj/item/nuclear_rod) || target.held_rod || target.chamber_state != CHAMBER_DOWN)
		return FALSE
	target.held_rod = drone.drop_carried(target, /obj/item/nuclear_rod)
	target.investigate_log("[drone] loaded [target.held_rod] into [target].", INVESTIGATE_REACTOR)
	target.update_icon(UPDATE_OVERLAYS)
	target.lower(FALSE)
	return TRUE

/// Opens the valves between the hot and cold loops. Omega's reactor loop needs these open
/datum/engine_job/fission_bridge_valves
	name = "Opening the loop's bridge valve"
	work_time = 1 SECONDS

/// Mappers mark the bridge valves with /obj/effect/mapping_helpers/engine_loop/bridge_valve
/datum/engine_job/fission_bridge_valves/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/atmospherics/binary/valve/valve as anything in checklist.in_reach(/obj/machinery/atmospherics/binary/valve))
		if(HAS_TRAIT(valve, TRAIT_ENGINE_LOOP_BRIDGE))
			. += valve

/datum/engine_job/fission_bridge_valves/is_done(obj/machinery/atmospherics/binary/valve/target)
	return target.open

/datum/engine_job/fission_bridge_valves/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/binary/valve/target)
	target.open()
	return TRUE

/// A job done on the reactor itself
/datum/engine_job/fission_reactor
	work_time = 1 SECONDS

/datum/engine_job/fission_reactor/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/fission/fission = checklist
	return fission.reactor ? list(fission.reactor) : list()

/// Waits for the loop to fill the reactor with nitrogen
/datum/engine_job/fission_reactor/charge
	name = "Filling the reactor with nitrogen"

/datum/engine_job/fission_reactor/charge/find_target(mob/living/basic/bot/engine_drone/drone)
	return

/datum/engine_job/fission_reactor/charge/is_done(obj/machinery/atmospherics/fission_reactor/target)
	return target.air_contents.total_moles() >= ENGINE_DRONE_FISSION_GAS

/// Raises the reactor's power target a step at a time while it stays cool
/datum/engine_job/fission_reactor/power_up
	name = "Raising the reactor's power"
	risky = TRUE
	/// When we last raised the power
	var/last_step = 0

/datum/engine_job/fission_reactor/power_up/find_target(mob/living/basic/bot/engine_drone/drone)
	. = ..()
	if(!. || world.time < last_step + ENGINE_DRONE_FISSION_STEP_WAIT)
		return null
	var/datum/engine_checklist/fission/fission = checklist
	if(fission.too_hot())
		return null
	// A loaded chamber that isn't working yet means the last step hasn't settled
	var/datum/engine_job/fission_rods/rods = fission.jobs[/datum/engine_job/fission_rods]
	for(var/obj/machinery/atmospherics/reactor_chamber/chamber as anything in rods.get_candidates(drone))
		if(chamber.held_rod && !chamber.operational)
			return null

/datum/engine_job/fission_reactor/power_up/is_done(obj/machinery/atmospherics/fission_reactor/target)
	return target.desired_power >= ENGINE_DRONE_FISSION_POWER

/// Goes to 20% first, then up 10% at a time
/datum/engine_job/fission_reactor/power_up/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	target.desired_power = target.desired_power < 20 ? 20 : min(target.desired_power + 10, ENGINE_DRONE_FISSION_POWER)
	target.investigate_log("power target set to [target.desired_power]% by [drone].", INVESTIGATE_REACTOR)
	last_step = world.time
	return TRUE

/// Each power step counts as a success on its own
/datum/engine_job/fission_reactor/power_up/work_done(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	return TRUE

/// Lowers the reactor's power target a step at a time during trouble
/datum/engine_job/fission_reactor/power_down
	name = "Lowering the reactor's power"
	/// When we last lowered the power
	var/last_step = 0

/datum/engine_job/fission_reactor/power_down/find_target(mob/living/basic/bot/engine_drone/drone)
	. = ..()
	if(world.time < last_step + ENGINE_DRONE_FISSION_STEP_WAIT)
		return null

/datum/engine_job/fission_reactor/power_down/is_done(obj/machinery/atmospherics/fission_reactor/target)
	return target.desired_power <= 0

/datum/engine_job/fission_reactor/power_down/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	target.desired_power = max(target.desired_power - 20, 0)
	target.investigate_log("power target lowered to [target.desired_power]% by [drone].", INVESTIGATE_REACTOR)
	last_step = world.time
	drone.report("Fission reactor in trouble ([checklist.in_trouble() || "cooling down"]): power down to [target.desired_power]%.")
	return TRUE

/// Each power step down counts as a success on its own
/datum/engine_job/fission_reactor/power_down/work_done(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	return TRUE

/// Sabotage job, turns the reactor's power target all the way up
/datum/engine_job/fission_reactor/max_power
	name = "Raising the reactor's power"

/datum/engine_job/fission_reactor/max_power/is_done(obj/machinery/atmospherics/fission_reactor/target)
	return target.desired_power >= 100

/datum/engine_job/fission_reactor/max_power/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/fission_reactor/target)
	target.desired_power = 100
	target.investigate_log("power target set to 100% by emagged [drone].", INVESTIGATE_REACTOR)
	return TRUE

#undef ENGINE_DRONE_FISSION_POWER
#undef ENGINE_DRONE_FISSION_DAMAGE_WAIT
#undef ENGINE_DRONE_FISSION_GAS
#undef ENGINE_DRONE_FISSION_SAFE
#undef ENGINE_DRONE_FISSION_STEP_WAIT
