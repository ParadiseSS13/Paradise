/// Emitter state when welded to the floor
#define ENGINE_DRONE_EMITTER_WELDED 2

/// Nitrogen canisters standing on the loop's ports get connected
/datum/engine_job/loop_canisters
	name = "Connecting nitrogen to the loop"
	work_time = 2 SECONDS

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

/// Every pump on the engine's cooling loop on and turned all the way up
/datum/engine_job/loop_pumps
	name = "Switching on the cooling loop"
	work_time = 1 SECONDS
	/// Pump names on Paradise's and Hippie's engine loops
	var/static/list/loop_pump_names = list(
		"gas to cooling loop", "cooling loop to gas", "cooling loop", "gas to filter", "gas to chamber", "filtered to gas",
		"pure to engine", "mix to gas", "gas to mix", "external gas to loop", "gas to cold loop", "cold loop to gas",
		"gas to loop", "filter to gas", "waste to filter", "hot to cold loop", "filtered loop to chamber", "filter to freezer",
		"freezer return", "cooling to unfiltered", "thermo to gas", "input toggle", "output toggle", "gas extraction", "gas intake",
		"port to cooling loop",
	)

/datum/engine_job/loop_pumps/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/list/pumps = checklist.in_reach(/obj/machinery/atmospherics/binary/pump)
	var/any_named = FALSE
	for(var/obj/machinery/atmospherics/binary/pump/pump as anything in pumps)
		if(lowertext(pump.name) in loop_pump_names)
			any_named = TRUE
			break
	. = list()
	for(var/obj/machinery/atmospherics/binary/pump/pump as anything in pumps)
		if(is_loop_pump(pump, any_named))
			. += pump

/// Loop pumps go by name; an unnamed one counts beside a canister port, or when the room names none of its pumps
/datum/engine_job/loop_pumps/proc/is_loop_pump(obj/machinery/atmospherics/binary/pump/pump, any_named)
	var/pump_name = lowertext(pump.name)
	if(findtext(pump_name, "bypass") || findtext(pump_name, "atmos"))
		return FALSE
	if(pump_name in loop_pump_names)
		return TRUE
	if(pump.name != initial(pump.name))
		return FALSE
	return !any_named || (locate(/obj/machinery/atmospherics/unary/portables_connector) in orange(1, pump))

/datum/engine_job/loop_pumps/is_done(obj/machinery/atmospherics/binary/pump/target)
	return target.on && target.target_pressure == MAX_OUTPUT_PRESSURE && !(target.stat & NOPOWER)

/datum/engine_job/loop_pumps/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/binary/pump/target)
	target.on = TRUE
	target.target_pressure = MAX_OUTPUT_PRESSURE
	target.update_icon()
	return TRUE

/// Bypasses send the cold gas round the engine, so they get shut
/datum/engine_job/loop_bypasses
	name = "Shutting the loop bypasses"
	work_time = 1 SECONDS

/datum/engine_job/loop_bypasses/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/atmospherics/binary/pump/pump as anything in checklist.in_reach(/obj/machinery/atmospherics/binary/pump))
		if(findtext(lowertext(pump.name), "bypass"))
			. += pump

/datum/engine_job/loop_bypasses/is_done(obj/machinery/atmospherics/binary/pump/target)
	return !target.on

/datum/engine_job/loop_bypasses/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/binary/pump/target)
	target.on = FALSE
	target.update_icon()
	return TRUE

/// Every filter on the loop on, keeping the gas it filters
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

/// Freezers on at their coldest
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

/// Collectors secured, each with a plasma tank from a tank dispenser, and switched on
/datum/engine_job/collectors
	name = "Loading the collectors"
	work_time = 2 SECONDS

/// Collectors this job loads
/datum/engine_job/collectors/proc/get_collectors(mob/living/basic/bot/engine_drone/drone)
	return list()

/// Tank dispensers with plasma this job fetches from
/datum/engine_job/collectors/proc/get_dispensers(mob/living/basic/bot/engine_drone/drone)
	return list()

/datum/engine_job/collectors/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return get_collectors(drone)

/// The next collector when the drone has a tank, else a dispenser to fetch one from
/datum/engine_job/collectors/find_target(mob/living/basic/bot/engine_drone/drone)
	. = ..()
	if(!. || istype(drone.carried, /obj/item/tank/internals/plasma))
		return
	var/obj/machinery/power/rad_collector/collector = .
	if(collector.loaded_tank?.air_contents.toxins())
		return
	var/list/ignored = drone.ai_controller?.blackboard[BB_TEMPORARY_IGNORE_LIST]
	for(var/obj/structure/dispenser/dispenser as anything in get_dispensers(drone))
		if(length(dispenser.stored_plasma_tanks) && !LAZYACCESS(ignored, dispenser))
			return dispenser
	return null

/datum/engine_job/collectors/is_done(atom/target)
	if(!istype(target, /obj/machinery/power/rad_collector))
		return FALSE
	var/obj/machinery/power/rad_collector/collector = target
	return collector.anchored && collector.active && collector.loaded_tank?.air_contents.toxins() > 0

/datum/engine_job/collectors/do_work(mob/living/basic/bot/engine_drone/drone, atom/target)
	if(istype(target, /obj/structure/dispenser))
		var/obj/structure/dispenser/dispenser = target
		if(!length(dispenser.stored_plasma_tanks) || drone.carried)
			return FALSE
		var/obj/item/tank/internals/plasma/tank = dispenser.stored_plasma_tanks[1]
		dispenser.stored_plasma_tanks -= tank
		dispenser.update_icon(UPDATE_OVERLAYS)
		drone.carry(tank)
		return TRUE
	var/obj/machinery/power/rad_collector/collector = target
	if(!collector.anchored)
		collector.anchored = TRUE
		collector.connect_to_network()
	if(collector.loaded_tank && !collector.loaded_tank.air_contents.toxins())
		collector.eject()
	if(!collector.loaded_tank && istype(drone.carried, /obj/item/tank/internals/plasma))
		collector.loaded_tank = drone.drop_carried(collector)
		collector.update_icons()
	if(!collector.active)
		collector.toggle_power()
	return TRUE

/datum/engine_job/collectors/work_done(mob/living/basic/bot/engine_drone/drone, atom/target)
	if(istype(target, /obj/structure/dispenser))
		return istype(drone.carried, /obj/item/tank/internals/plasma)
	return is_done(target)

/// Emitters already secured in the engine room welded down and switched on, after everything before them
/datum/engine_job/emitters
	name = "Switching on the emitters"
	risky = TRUE
	work_time = 4 SECONDS

/// Emitters this job switches on
/datum/engine_job/emitters/proc/get_emitters(mob/living/basic/bot/engine_drone/drone)
	return list()

/datum/engine_job/emitters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/obj/machinery/power/emitter/emitter as anything in get_emitters(drone))
		if(emitter.anchored)
			. += emitter

/datum/engine_job/emitters/is_done(obj/machinery/power/emitter/target)
	return target.active && target.state == ENGINE_DRONE_EMITTER_WELDED

/datum/engine_job/emitters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/emitter/target)
	target.state = ENGINE_DRONE_EMITTER_WELDED
	target.connect_to_network()
	target.active = TRUE
	target.update_icon()
	return TRUE

/datum/engine_job/emitters/why_not(obj/machinery/power/emitter/target)
	if(!target.powernet)
		return "has no power cable"
	return ..()

/// In trouble: every emitter off
/datum/engine_job/emitters_off
	name = "Switching off the emitters"
	work_time = 1 SECONDS

/// Emitters this job switches off
/datum/engine_job/emitters_off/proc/get_emitters(mob/living/basic/bot/engine_drone/drone)
	return list()

/datum/engine_job/emitters_off/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return get_emitters(drone)

/datum/engine_job/emitters_off/is_done(obj/machinery/power/emitter/target)
	return !target.active

/datum/engine_job/emitters_off/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/emitter/target)
	target.active = FALSE
	target.update_icon()
	drone.report("[capitalize(checklist.name)] in trouble ([checklist.in_trouble() || "cooling down"]): emitters off.")
	return TRUE

/// Things sorted nearest the center first
/proc/engine_drone_nearest_first(list/things, atom/center)
	var/list/by_distance = list()
	for(var/atom/thing as anything in things)
		by_distance[thing] = get_dist(thing, center)
	sortTim(by_distance, GLOBAL_PROC_REF(cmp_numeric_asc), TRUE)
	. = list()
	for(var/atom/thing as anything in by_distance)
		. += thing

/// Sabotage: the engine's loop pumps and filters off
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
	return TRUE

#undef ENGINE_DRONE_EMITTER_WELDED
