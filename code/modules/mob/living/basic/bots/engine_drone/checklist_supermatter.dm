/// How far from the crystal its loop and machines go
#define ENGINE_DRONE_SM_REACH 22
/// Crystal turf temperature that counts as trouble, in kelvin
#define ENGINE_DRONE_SM_HOT 5000
/// How often the machines in reach are looked up again
#define ENGINE_DRONE_SCOPE_REFRESH (30 SECONDS)

/// Supermatter: nitrogen on the loop, the loop running, the chamber's air moving, collectors loaded, then the emitters
/datum/engine_checklist/supermatter
	name = "supermatter"
	order = 20
	job_types = list(
		/datum/engine_job/sm_connect_canisters,
		/datum/engine_job/sm_loop_pumps,
		/datum/engine_job/sm_bypasses_shut,
		/datum/engine_job/sm_filters,
		/datum/engine_job/sm_freezers,
		/datum/engine_job/sm_chamber_air,
		/datum/engine_job/collectors/supermatter,
		/datum/engine_job/sm_emitters,
	)
	trouble_job_types = list(/datum/engine_job/sm_emitters_off)
	/// Machine type to the machines of that type in reach, looked up every ENGINE_DRONE_SCOPE_REFRESH
	var/list/scope_cache = list()
	/// When scope_cache was filled
	var/scope_time = 0
	/// The engine's crystal, found when the checklist is made
	var/obj/machinery/atmospherics/supermatter_crystal/engine_crystal

/datum/engine_checklist/supermatter/Destroy()
	engine_crystal = null
	scope_cache.Cut()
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

/// Whether an atom is in an engine room within reach of the crystal
/datum/engine_checklist/supermatter/proc/in_engine_room(atom/thing)
	var/obj/machinery/atmospherics/supermatter_crystal/crystal = crystal()
	if(!crystal || thing.z != crystal.z || get_dist(thing, crystal) > ENGINE_DRONE_SM_REACH)
		return FALSE
	var/area/room = get_area(thing)
	return room == get_area(crystal) || room.type == /area/station/engineering || istype(room, /area/station/engineering/engine) || istype(room, /area/station/engineering/control) || istype(room, /area/station/engineering/controlroom)

/// Things of a type in the engine rooms around the crystal, nearest first
/datum/engine_checklist/supermatter/proc/in_reach(thing_type)
	if(world.time > scope_time + ENGINE_DRONE_SCOPE_REFRESH)
		scope_cache.Cut()
		scope_time = world.time
	if(scope_cache[thing_type])
		return scope_cache[thing_type]
	var/obj/machinery/atmospherics/supermatter_crystal/crystal = crystal()
	var/list/found = list()
	if(crystal)
		var/list/candidates = ispath(thing_type, /obj/machinery) ? SSmachines.get_by_type(thing_type) : range(ENGINE_DRONE_SM_REACH, crystal)
		for(var/atom/thing as anything in candidates)
			if(istype(thing, thing_type) && in_engine_room(thing))
				found += thing
		found = engine_drone_nearest_first(found, crystal)
	scope_cache[thing_type] = found
	return found

/// Nitrogen canisters standing on the loop's ports get connected
/datum/engine_job/sm_connect_canisters
	name = "Connecting nitrogen to the loop"
	work_time = 2 SECONDS

/datum/engine_job/sm_connect_canisters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	. = list()
	for(var/obj/machinery/atmospherics/portable/canister/nitrogen/canister as anything in sm.in_reach(/obj/machinery/atmospherics/portable/canister/nitrogen))
		if(locate(/obj/machinery/atmospherics/unary/portables_connector) in canister.loc)
			. += canister

/datum/engine_job/sm_connect_canisters/is_done(obj/machinery/atmospherics/portable/canister/target)
	return !!target.connected_port

/datum/engine_job/sm_connect_canisters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/portable/canister/target)
	var/obj/machinery/atmospherics/unary/portables_connector/port = locate() in target.loc
	target.connect(port)
	return TRUE

/// Every pump on the cooling loop on and turned all the way up
/datum/engine_job/sm_loop_pumps
	name = "Switching on the cooling loop"
	work_time = 1 SECONDS
	/// Pump names on Paradise's and Hippie's supermatter loops
	var/static/list/loop_pump_names = list(
		"gas to cooling loop", "cooling loop to gas", "cooling loop", "gas to filter", "gas to chamber", "filtered to gas",
		"pure to engine", "mix to gas", "gas to mix", "external gas to loop", "gas to cold loop", "cold loop to gas",
		"gas to loop", "filter to gas", "waste to filter", "hot to cold loop", "filtered loop to chamber", "filter to freezer",
		"freezer return", "cooling to unfiltered", "thermo to gas", "input toggle", "output toggle",
	)

/datum/engine_job/sm_loop_pumps/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	. = list()
	for(var/obj/machinery/atmospherics/binary/pump/pump as anything in sm.in_reach(/obj/machinery/atmospherics/binary/pump))
		if(is_loop_pump(pump))
			. += pump

/// Loop pumps go by name; an unnamed pump in the engine room is one too, as beside the nitrogen ports
/datum/engine_job/sm_loop_pumps/proc/is_loop_pump(obj/machinery/atmospherics/binary/pump/pump)
	var/pump_name = lowertext(pump.name)
	if(findtext(pump_name, "bypass") || findtext(pump_name, "atmos"))
		return FALSE
	return (pump_name in loop_pump_names) || pump.name == initial(pump.name)

/datum/engine_job/sm_loop_pumps/is_done(obj/machinery/atmospherics/binary/pump/target)
	return target.on && target.target_pressure == MAX_OUTPUT_PRESSURE && !(target.stat & NOPOWER)

/datum/engine_job/sm_loop_pumps/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/binary/pump/target)
	target.on = TRUE
	target.target_pressure = MAX_OUTPUT_PRESSURE
	target.update_icon()
	return TRUE

/// Bypasses send the cold gas round the chamber, so they get shut
/datum/engine_job/sm_bypasses_shut
	name = "Shutting the loop bypasses"
	work_time = 1 SECONDS

/datum/engine_job/sm_bypasses_shut/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	. = list()
	for(var/obj/machinery/atmospherics/binary/pump/pump as anything in sm.in_reach(/obj/machinery/atmospherics/binary/pump))
		if(findtext(lowertext(pump.name), "bypass"))
			. += pump

/datum/engine_job/sm_bypasses_shut/is_done(obj/machinery/atmospherics/binary/pump/target)
	return !target.on

/datum/engine_job/sm_bypasses_shut/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/binary/pump/target)
	target.on = FALSE
	target.update_icon()
	return TRUE

/// Every filter on the loop on, keeping the gas it filters
/datum/engine_job/sm_filters
	name = "Switching on the loop filters"
	work_time = 1 SECONDS

/datum/engine_job/sm_filters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	return sm.in_reach(/obj/machinery/atmospherics/trinary/filter)

/datum/engine_job/sm_filters/is_done(obj/machinery/atmospherics/trinary/filter/target)
	return target.on && !(target.stat & NOPOWER)

/datum/engine_job/sm_filters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/trinary/filter/target)
	target.on = TRUE
	target.update_icon()
	return TRUE

/// Freezers on at their coldest
/datum/engine_job/sm_freezers
	name = "Switching on the freezers"
	work_time = 1 SECONDS

/datum/engine_job/sm_freezers/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	. = list()
	for(var/obj/machinery/atmospherics/unary/thermomachine/freezer as anything in sm.in_reach(/obj/machinery/atmospherics/unary/thermomachine))
		if(freezer.cooling)
			. += freezer

/datum/engine_job/sm_freezers/is_done(obj/machinery/atmospherics/unary/thermomachine/target)
	return target.on && target.target_temperature == target.min_temperature && !(target.stat & NOPOWER)

/datum/engine_job/sm_freezers/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/atmospherics/unary/thermomachine/target)
	target.target_temperature = target.min_temperature
	target.on = TRUE
	target.change_power_mode(ACTIVE_POWER_USE)
	target.update_icon()
	return TRUE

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

/datum/engine_job/collectors/supermatter/get_collectors(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	return sm.in_reach(/obj/machinery/power/rad_collector)

/datum/engine_job/collectors/supermatter/get_dispensers(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	return sm.in_reach(/obj/structure/dispenser)

/// Emitters already secured in the engine rooms welded down and switched on, last of all
/datum/engine_job/sm_emitters
	name = "Switching on the emitters"
	risky = TRUE
	work_time = 4 SECONDS

/datum/engine_job/sm_emitters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	. = list()
	for(var/obj/machinery/power/emitter/emitter as anything in sm.in_reach(/obj/machinery/power/emitter))
		if(emitter.anchored)
			. += emitter

/datum/engine_job/sm_emitters/is_done(obj/machinery/power/emitter/target)
	return target.active && target.state == 2

/datum/engine_job/sm_emitters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/emitter/target)
	target.state = 2
	target.connect_to_network()
	target.active = TRUE
	target.update_icon()
	return TRUE

/datum/engine_job/sm_emitters/why_not(obj/machinery/power/emitter/target)
	if(!target.powernet)
		return "has no power cable"
	return ..()

/// In trouble: every emitter off
/datum/engine_job/sm_emitters_off
	name = "Switching off the emitters"
	work_time = 1 SECONDS

/datum/engine_job/sm_emitters_off/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	return sm.in_reach(/obj/machinery/power/emitter)

/datum/engine_job/sm_emitters_off/is_done(obj/machinery/power/emitter/target)
	return !target.active

/datum/engine_job/sm_emitters_off/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/emitter/target)
	target.active = FALSE
	target.update_icon()
	drone.report("Supermatter in trouble ([checklist.in_trouble() || "cooling down"]): emitters off.")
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

#undef ENGINE_DRONE_SM_REACH
#undef ENGINE_DRONE_SM_HOT
#undef ENGINE_DRONE_SCOPE_REFRESH
