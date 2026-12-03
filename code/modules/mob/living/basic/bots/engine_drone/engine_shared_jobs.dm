// Jobs shared between engines

/// Connects nitrogen canisters sitting on the loop's connector ports
/datum/engine_job/loop_canisters
	name = "Connecting nitrogen to the loop"

/datum/engine_job/loop_canisters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/atmospherics/portable/canister/nitrogen/canister as anything in checklist.in_reach(/obj/machinery/atmospherics/portable/canister/nitrogen))
		if(locate(/obj/machinery/atmospherics/unary/portables_connector) in canister.loc)
			. += canister

/datum/engine_job/loop_canisters/is_done(obj/machinery/atmospherics/portable/canister/target)
	return !!target.connected_port

/datum/engine_job/loop_canisters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/portable/canister/target)
	var/obj/machinery/atmospherics/unary/portables_connector/port = locate() in target.loc
	target.connect(port)
	return TRUE

/// Turns on every cooling loop pump at full pressure
/datum/engine_job/loop_pumps
	name = "Switching on the cooling loop"
	work_time = 1 SECONDS
	required_machines = "cooling loop pumps"

/// Mappers mark the loop's pumps with /obj/effect/mapping_helpers/engine_loop/pump
/datum/engine_job/loop_pumps/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/atmospherics/binary/pump/pump as anything in checklist.in_reach(/obj/machinery/atmospherics/binary/pump))
		if(HAS_TRAIT(pump, TRAIT_ENGINE_LOOP_PUMP))
			. += pump

/datum/engine_job/loop_pumps/is_done(obj/machinery/atmospherics/binary/pump/target)
	return target.on && target.target_pressure == MAX_OUTPUT_PRESSURE && !(target.stat & NOPOWER)

/datum/engine_job/loop_pumps/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/binary/pump/target)
	target.on = TRUE
	target.target_pressure = MAX_OUTPUT_PRESSURE
	target.update_icon()
	return TRUE

/// Turns off the loop's bypass pumps
/datum/engine_job/loop_bypasses
	name = "Shutting the loop bypasses"
	work_time = 1 SECONDS

/// Mappers mark the bypass pumps with /obj/effect/mapping_helpers/engine_loop/bypass
/datum/engine_job/loop_bypasses/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/atmospherics/binary/pump/pump as anything in checklist.in_reach(/obj/machinery/atmospherics/binary/pump))
		if(HAS_TRAIT(pump, TRAIT_ENGINE_LOOP_BYPASS))
			. += pump

/datum/engine_job/loop_bypasses/is_done(obj/machinery/atmospherics/binary/pump/target)
	return !target.on

/datum/engine_job/loop_bypasses/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/binary/pump/target)
	target.on = FALSE
	target.update_icon()
	return TRUE

/// Turns on the loop's gas filters, leaving their filter settings alone
/datum/engine_job/loop_filters
	name = "Switching on the loop filters"
	work_time = 1 SECONDS

/datum/engine_job/loop_filters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return checklist.in_reach(/obj/machinery/atmospherics/trinary/filter)

/datum/engine_job/loop_filters/is_done(obj/machinery/atmospherics/trinary/filter/target)
	return target.on && !(target.stat & NOPOWER)

/datum/engine_job/loop_filters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/trinary/filter/target)
	target.on = TRUE
	target.update_icon()
	return TRUE

/// Turns on the freezers at their coldest setting
/datum/engine_job/loop_freezers
	name = "Switching on the freezers"
	work_time = 1 SECONDS

/datum/engine_job/loop_freezers/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/atmospherics/unary/thermomachine/freezer as anything in checklist.in_reach(/obj/machinery/atmospherics/unary/thermomachine))
		if(freezer.cooling)
			. += freezer

/datum/engine_job/loop_freezers/is_done(obj/machinery/atmospherics/unary/thermomachine/target)
	return target.on && target.target_temperature == target.min_temperature && !(target.stat & NOPOWER)

/datum/engine_job/loop_freezers/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/unary/thermomachine/target)
	target.target_temperature = target.min_temperature
	target.on = TRUE
	target.change_power_mode(ACTIVE_POWER_USE)
	target.update_icon()
	return TRUE

/// Bolts down the radiation collectors, loads them with plasma tanks and turns them on
/datum/engine_job/collectors
	name = "Loading the collectors"

/datum/engine_job/collectors/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return checklist.in_reach(/obj/machinery/power/rad_collector)

/// Returns TRUE if the collector holds a tank with plasma left in it
/datum/engine_job/collectors/proc/has_fuel(obj/machinery/power/rad_collector/collector)
	return collector.loaded_tank?.air_contents.toxins() > 0

/datum/engine_job/collectors/is_done(obj/machinery/power/rad_collector/target)
	return target.anchored && target.active && has_fuel(target)

/// Needs a plasma tank brought over unless it already has fuel
/datum/engine_job/collectors/needs_fetch(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/rad_collector/target)
	return !drone.carrying(/obj/item/tank/internals/plasma) && !has_fuel(target)

/// Returns a tank dispenser in the engine room that still has plasma tanks
/datum/engine_job/collectors/find_source(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/rad_collector/target)
	if(length(drone.carried))
		return null
	var/any_tanks = FALSE
	for(var/obj/structure/dispenser/dispenser as anything in checklist.in_reach(/obj/structure/dispenser))
		if(!length(dispenser.stored_plasma_tanks))
			continue
		any_tanks = TRUE
		if(!drone.ignores(dispenser))
			return dispenser
	if(!any_tanks)
		drone.report("[capitalize(checklist.name)]: no plasma tanks left in the engine room for the collectors.", once = TRUE)
	return null

/datum/engine_job/collectors/is_source(atom/thing)
	return istype(thing, /obj/structure/dispenser)

/// Takes a plasma tank out of the dispenser for each collector that still needs one
/datum/engine_job/collectors/fetch(mob/living/basic/bot/engine_drone/drone, obj/structure/dispenser/source)
	if(!length(source.stored_plasma_tanks) || length(drone.carried))
		return FALSE
	var/tanks_needed = 0
	for(var/obj/machinery/power/rad_collector/collector as anything in get_candidates(drone))
		if(!is_done(collector) && !has_fuel(collector))
			tanks_needed++
	tanks_needed = clamp(tanks_needed, 1, ENGINE_DRONE_MAX_CARRIED)
	while(tanks_needed > 0 && length(source.stored_plasma_tanks))
		var/obj/item/tank/internals/plasma/tank = source.stored_plasma_tanks[1]
		source.stored_plasma_tanks -= tank
		drone.carry(tank)
		tanks_needed--
	source.update_icon(UPDATE_OVERLAYS)
	return TRUE

/datum/engine_job/collectors/wants(mob/living/basic/bot/engine_drone/drone, obj/item/item)
	if(!istype(item, /obj/item/tank/internals/plasma))
		return FALSE
	for(var/obj/machinery/power/rad_collector/collector as anything in get_candidates(drone))
		if(!is_done(collector) && !has_fuel(collector))
			return TRUE
	return FALSE

/datum/engine_job/collectors/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/rad_collector/target)
	if(!target.anchored)
		target.anchored = TRUE
		target.connect_to_network()
	// Swap out an empty tank
	if(target.loaded_tank && !has_fuel(target))
		target.eject()
	if(!target.loaded_tank && drone.carrying(/obj/item/tank/internals/plasma))
		target.loaded_tank = drone.drop_carried(target, /obj/item/tank/internals/plasma)
		target.update_icons()
	if(!target.active)
		target.toggle_power()
	return TRUE

/datum/engine_job/collectors/why_not(atom/target)
	if(is_source(target))
		return "has no plasma tanks left"
	return ..()

/// Welds down the bolted emitters and turns them on
/datum/engine_job/emitters
	name = "Switching on the emitters"
	risky = TRUE
	work_time = 4 SECONDS
	required_machines = "emitters"
	/// When we first saw every emitter on with no power to fire
	var/no_power_since = 0

/// Only bolted emitters count. Loose ones might not be aimed at the engine
/datum/engine_job/emitters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/power/emitter/emitter as anything in checklist.in_reach(/obj/machinery/power/emitter))
		if(emitter.anchored)
			. += emitter

/datum/engine_job/emitters/is_done(obj/machinery/power/emitter/target)
	return target.active && target.state == EMITTER_WELDED

/datum/engine_job/emitters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/emitter/target)
	target.state = EMITTER_WELDED
	target.connect_to_network()
	if(!target.active)
		target.toggle_power(drone, "Build pressed by [drone.builder_key]")
	return TRUE

/datum/engine_job/emitters/why_not(obj/machinery/power/emitter/target)
	if(!target.powernet)
		return "has no power cable"
	return ..()

/// Returns TRUE if every emitter is switched on but none of them has the power to fire
/datum/engine_job/emitters/proc/no_power(mob/living/basic/bot/engine_drone/drone)
	var/list/emitters = get_candidates(drone)
	if(!length(emitters))
		return FALSE
	for(var/obj/machinery/power/emitter/emitter as anything in emitters)
		if(!emitter.active || emitter.powered || emitter.get_surplus() >= emitter.active_power_consumption)
			return FALSE
	return TRUE

/// Returns TRUE if the emitters have had no power to fire for 20 seconds. Fresh ones show no power until their first tick
/datum/engine_job/emitters/proc/stuck_without_power(mob/living/basic/bot/engine_drone/drone)
	if(!no_power(drone))
		no_power_since = 0
		return FALSE
	if(!no_power_since)
		no_power_since = world.time
	return world.time >= no_power_since + 20 SECONDS

/// Reports when every emitter is switched on but none of them has the power to fire
/datum/engine_job/emitters/proc/report_no_power(mob/living/basic/bot/engine_drone/drone)
	if(!stuck_without_power(drone))
		return
	var/smes_charge
	for(var/obj/machinery/power/emitter/emitter as anything in get_candidates(drone))
		for(var/obj/machinery/power/smes/smes in emitter.powernet?.nodes)
			smes_charge += smes.charge
	if(!isnull(smes_charge) && smes_charge < 1)
		drone.report("[capitalize(checklist.name)]: the emitters are on but have no power to fire. The SMES powering them are empty.", once = TRUE)
	else
		drone.report("[capitalize(checklist.name)]: the emitters are on but have no power to fire.", once = TRUE)

/// Keeps the emitters on during trouble, for the singularity's field generators
/datum/engine_job/emitters/keep
	name = "Keeping the emitters on"
	risky = FALSE

/// Turns every emitter off during trouble
/datum/engine_job/emitters_off
	name = "Switching off the emitters"
	work_time = 1 SECONDS

/datum/engine_job/emitters_off/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return checklist.in_reach(/obj/machinery/power/emitter)

/datum/engine_job/emitters_off/is_done(obj/machinery/power/emitter/target)
	return !target.active

/datum/engine_job/emitters_off/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/emitter/target)
	if(target.active)
		target.toggle_power(drone)
	drone.report("[capitalize(checklist.name)] in trouble ([checklist.in_trouble() || "cooling down"]): emitters off.")
	return TRUE

/// Shuts the radiation shutters once the engine runs. Warns first and never closes them on anyone
/datum/engine_job/room_shutters
	name = "Shutting the radiation shutters"
	work_time = 5 SECONDS

/// Returns the radiation shutters that this button works
/datum/engine_job/room_shutters/proc/shutters_for(obj/machinery/door_control/button)
	. = list()
	for(var/obj/machinery/door/poddoor/shutters/radiation/shutter in GLOB.airlocks)
		if(shutter.id_tag == button.id && shutter.z == button.z)
			. += shutter

/// Returns the buttons in the engine's rooms that work radiation shutters
/datum/engine_job/room_shutters/proc/buttons()
	. = list()
	for(var/obj/machinery/door_control/button as anything in checklist.in_reach(/obj/machinery/door_control))
		if(length(shutters_for(button)))
			. += button

/// Returns TRUE once shutting the shutters won't lock the drone out of its work
/datum/engine_job/room_shutters/proc/ready()
	return checklist.running()

/datum/engine_job/room_shutters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return ready() ? buttons() : list()

/// Done when the button's shutters are all shut. Ignores shutters welded open
/datum/engine_job/room_shutters/is_done(obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(!shutter.density && !shutter.operating && !shutter.welded)
			return FALSE
	return TRUE

/// Don't stand under a shutter
/datum/engine_job/room_shutters/spot_allowed(turf/spot)
	return !(locate(/obj/machinery/door/poddoor) in spot)

/// Returns TRUE if a mob or mech is in the shutter's way
/datum/engine_job/room_shutters/proc/blocked(obj/machinery/door/poddoor/shutter)
	for(var/turf/spot as anything in shutter.get_airlock_turfs())
		if((locate(/mob/living) in spot) || (locate(/obj/mecha) in spot))
			return TRUE
	return FALSE

/// Warns everyone nearby and on the radio before the shutters close
/datum/engine_job/room_shutters/start_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/door_control/target)
	var/warning = "Shutting the [checklist.name]'s radiation shutters in [work_time / (1 SECONDS)] seconds. Stand clear!"
	drone.speak(warning)
	drone.report(warning)
	playsound(drone, 'sound/machines/warning-buzzer.ogg', 50, FALSE)
	var/list/in_the_way = list()
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(!shutter.density)
			for(var/mob/living/nearby in range(1, shutter))
				in_the_way |= nearby
	for(var/mob/living/nearby as anything in in_the_way)
		to_chat(nearby, SPAN_USERDANGER("The radiation shutters beside you are about to shut!"))

/// Shuts every shutter with nobody in the way. Blocked ones get tried again later
/datum/engine_job/room_shutters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(!shutter.density && !blocked(shutter))
			INVOKE_ASYNC(src, PROC_REF(shut), shutter)
	return TRUE

/// Closes a shutter, reopening it if someone steps in while it closes
/datum/engine_job/room_shutters/proc/shut(obj/machinery/door/poddoor/shutter)
	INVOKE_ASYNC(shutter, TYPE_PROC_REF(/obj/machinery/door/poddoor, close))
	if(shutter.operating != DOOR_CLOSING)
		return
	// A safe shutter won't close over a window. Turn safe on after close() has started
	shutter.safe = TRUE
	UNTIL(QDELETED(shutter) || shutter.operating != DOOR_CLOSING)
	shutter.safe = initial(shutter.safe)

/datum/engine_job/room_shutters/why_not(obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(!shutter.density && blocked(shutter))
			return "can't shut a shutter with someone in the way"
	return ..()

/// Sabotage job, turns off the loop's pumps and filters
/datum/engine_job/sabotage_loop
	name = "Switching off the cooling loop"
	work_time = 1 SECONDS

/datum/engine_job/sabotage_loop/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_job/loop_pumps/pumps = checklist.jobs[/datum/engine_job/loop_pumps]
	return pumps.get_candidates(drone) + checklist.in_reach(/obj/machinery/atmospherics/trinary/filter)

/datum/engine_job/sabotage_loop/is_done(obj/machinery/atmospherics/target)
	var/obj/machinery/atmospherics/binary/pump/pump = target
	if(istype(pump))
		return !pump.on
	var/obj/machinery/atmospherics/trinary/filter/filter = target
	return !filter.on

/datum/engine_job/sabotage_loop/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/target)
	var/obj/machinery/atmospherics/binary/pump/pump = target
	if(istype(pump))
		pump.on = FALSE
	else
		var/obj/machinery/atmospherics/trinary/filter/filter = target
		filter.on = FALSE
	target.update_icon()
	target.investigate_log("was switched off by emagged [drone]", INVESTIGATE_ATMOS)
	return TRUE
