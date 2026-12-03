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
	/// The free cable knot picked for a spare PACMAN
	var/turf/spare_spot

/datum/engine_checklist/supermatter/Destroy()
	engine_crystal = null
	spare_spot = null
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
	var/obj/machinery/power/port_gen/pacman/spare = spare_generator()
	if(spare?.active)
		// A spare PACMAN we just started takes a moment to get the emitters firing
		var/datum/engine_job/spare_generator_fuel/fuel = jobs[/datum/engine_job/spare_generator_fuel]
		if(world.time > fuel.started_at + 30 SECONDS && emitters.no_power(drone))
			drone.report("Supermatter: the spare PACMAN is running, but the rest of the emitters' grid uses all its power.", once = TRUE)
		return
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

/// Returns the power grid the emitters are wired into
/datum/engine_checklist/supermatter/proc/emitter_grid()
	for(var/obj/machinery/power/emitter/emitter as anything in in_reach(/obj/machinery/power/emitter))
		if(emitter.anchored && emitter.powernet)
			return emitter.powernet
	return null

/// Returns the PACMAN bolted down on the emitters' grid, if there is one
/datum/engine_checklist/supermatter/proc/spare_generator()
	var/datum/regional_powernet/grid = emitter_grid()
	for(var/obj/machinery/power/port_gen/pacman/pacman in grid?.nodes)
		if(pacman.anchored)
			return pacman
	return null

/// Returns the PACMAN in engineering nearest the crystal that nobody is running
/datum/engine_checklist/supermatter/proc/find_spare_generator(mob/living/basic/bot/engine_drone/drone)
	var/obj/machinery/atmospherics/supermatter_crystal/crystal = crystal()
	var/obj/machinery/power/port_gen/pacman/best
	for(var/obj/machinery/power/port_gen/pacman/pacman as anything in SSmachines.get_by_type(/obj/machinery/power/port_gen/pacman))
		if(pacman.z != drone.z || pacman.active || pacman.is_broken() || drone.ignores(pacman) || !istype(get_area(pacman), /area/station/engineering))
			continue
		if(!best || get_dist(pacman, crystal) < get_dist(best, crystal))
			best = pacman
	return best

/// Returns a free cable knot on the emitters' grid in the engine rooms outside the chamber, nearest the PACMAN
/datum/engine_checklist/supermatter/proc/spare_generator_spot(obj/machinery/power/port_gen/pacman/pacman)
	if(spare_spot && !spare_spot.is_blocked_turf(exclude_mobs = TRUE))
		return spare_spot
	spare_spot = null
	var/datum/regional_powernet/grid = emitter_grid()
	var/obj/machinery/atmospherics/supermatter_crystal/crystal = crystal()
	if(!grid || !crystal)
		return null
	var/area/chamber = get_area(crystal)
	var/best_distance = INFINITY
	for(var/obj/structure/cable/cable as anything in grid.cables)
		if(cable.d1 != NO_DIRECTION)
			continue
		var/turf/spot = get_turf(cable)
		if(get_area(spot) == chamber || !in_engine_room(spot) || spot.density || spot.is_blocked_turf(exclude_mobs = TRUE) || !out_of_the_way(spot))
			continue
		var/distance = get_dist(spot, pacman)
		if(distance < best_distance)
			best_distance = distance
			spare_spot = spot
	return spare_spot

/// Returns TRUE if a machine on this tile wouldn't block the way through
/datum/engine_checklist/supermatter/proc/out_of_the_way(turf/spot)
	// Going round the eight tiles next to it, the open ones have to be all in one stretch
	var/openings = 0
	var/turf/last = get_step(spot, NORTHWEST)
	var/last_open = last && !last.density && !last.is_blocked_turf(exclude_mobs = TRUE)
	for(var/direction in list(NORTH, NORTHEAST, EAST, SOUTHEAST, SOUTH, SOUTHWEST, WEST, NORTHWEST))
		var/turf/next = get_step(spot, direction)
		var/open = next && !next.density && !next.is_blocked_turf(exclude_mobs = TRUE)
		if(open && !last_open)
			openings++
		last_open = open
	return openings <= 1

/// Tows a spare PACMAN onto the emitters' grid when they have no power
/datum/engine_job/spare_generator
	name = "Bringing over a spare PACMAN"
	work_time = 3 SECONDS

/datum/engine_job/spare_generator/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	var/obj/machinery/power/port_gen/pacman/placed = sm.spare_generator()
	if(placed)
		return list(get_turf(placed))
	var/datum/engine_job/emitters/emitters = sm.jobs[/datum/engine_job/emitters]
	if(sm.running() || !emitters.stuck_without_power(drone))
		return list()
	var/obj/machinery/power/port_gen/pacman/spare = istype(drone.towed, /obj/machinery/power/port_gen/pacman) ? drone.towed : sm.find_spare_generator(drone)
	if(!spare)
		drone.report("Supermatter: the emitters have no power and there's no spare PACMAN in engineering.", once = TRUE)
		return list()
	var/turf/spot = sm.spare_generator_spot(spare)
	if(!spot)
		drone.report("Supermatter: the emitters have no power and there's no free cable knot near the engine for a PACMAN.", once = TRUE)
		return list()
	return list(spot)

/datum/engine_job/spare_generator/is_done(turf/target)
	for(var/obj/machinery/power/port_gen/pacman/pacman in target)
		if(pacman.anchored && pacman.powernet)
			return TRUE
	return FALSE

/// Needs the PACMAN fetched unless we're already towing one
/datum/engine_job/spare_generator/needs_fetch(mob/living/basic/bot/engine_drone/drone, turf/target)
	return !istype(drone.towed, /obj/machinery/power/port_gen/pacman)

/// Returns the PACMAN in engineering nearest the crystal that nobody is running
/datum/engine_job/spare_generator/find_source(mob/living/basic/bot/engine_drone/drone, turf/target)
	var/datum/engine_checklist/supermatter/sm = checklist
	var/obj/machinery/power/port_gen/pacman/best = sm.find_spare_generator(drone)
	if(!best)
		return null
	drone.report("Supermatter: the emitters have no power. Bringing over the PACMAN from [get_area_name(best, TRUE)].", once = TRUE)
	return best

/datum/engine_job/spare_generator/is_source(atom/thing)
	return istype(thing, /obj/machinery/power/port_gen/pacman)

/// Unbolts the PACMAN if needed and starts towing it
/datum/engine_job/spare_generator/fetch(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/port_gen/pacman/source)
	if(source.active)
		return FALSE
	source.disconnect_from_network()
	drone.start_towing(source)
	return drone.towed == source

/// Bolts the PACMAN down on the cable knot
/datum/engine_job/spare_generator/do_work(mob/living/basic/bot/engine_drone/drone, turf/target)
	var/obj/machinery/power/port_gen/pacman/pacman = drone.towed
	if(!istype(pacman) || get_dist(pacman, target) > 2)
		return FALSE
	drone.stop_towing()
	pacman.forceMove(target)
	pacman.anchored = TRUE
	pacman.connect_to_network()
	return TRUE

/// Fuels the spare PACMAN with plasma sheets and switches it on. Stops once the engine runs
/datum/engine_job/spare_generator_fuel
	name = "Fuelling the spare PACMAN"
	work_time = 3 SECONDS
	/// Room the plasma sheets are shut in while we go open its blast doors
	var/area/shut_room
	/// When we last started the spare PACMAN
	var/started_at = 0

/datum/engine_job/spare_generator_fuel/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/supermatter/sm = checklist
	if(sm.running())
		return list()
	var/obj/machinery/power/port_gen/pacman/pacman = sm.spare_generator()
	return pacman ? list(pacman) : list()

/datum/engine_job/spare_generator_fuel/is_done(obj/machinery/power/port_gen/pacman/target)
	return target.active && target.has_fuel()

/// Needs plasma sheets brought over unless it has some left
/datum/engine_job/spare_generator_fuel/needs_fetch(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/port_gen/pacman/target)
	return !target.sheets && !drone.carrying(/obj/item/stack/sheet/mineral/plasma)

/// Returns the nearest plasma sheets in engineering or their crate, or the button for the blast doors they're behind
/datum/engine_job/spare_generator_fuel/find_source(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/port_gen/pacman/target)
	shut_room = null
	if(length(drone.carried))
		return null
	var/atom/best
	for(var/area/station/engineering/room in GLOB.all_areas)
		if(room.z != drone.z)
			continue
		for(var/obj/item/stack/sheet/mineral/plasma/sheets in room)
			if(!isturf(sheets.loc) || drone.ignores(sheets))
				continue
			if(!best || get_dist(sheets, target) < get_dist(best, target))
				best = sheets
		for(var/obj/structure/closet/box in room)
			if(box.opened || box.locked || box.welded || drone.ignores(box) || !(locate(/obj/item/stack/sheet/mineral/plasma) in box))
				continue
			if(!best || get_dist(box, target) < get_dist(best, target))
				best = box
	if(!best)
		drone.report("Supermatter: no plasma sheets in engineering for the spare PACMAN.", once = TRUE)
		return null
	var/obj/machinery/door_control/button = blast_door_button(drone, best)
	if(button)
		shut_room = get_area(best)
		return button
	return best

/// Returns the button that opens the blast doors the source is shut in behind. Null if there's another way in
/datum/engine_job/spare_generator_fuel/proc/blast_door_button(mob/living/basic/bot/engine_drone/drone, atom/source)
	var/area/room = get_area(source)
	var/obj/machinery/door/poddoor/shut_door
	for(var/obj/machinery/door/door as anything in GLOB.airlocks)
		if(door.z != source.z || get_dist(door, source) > 10 || !on_edge(door, room))
			continue
		if(istype(door, /obj/machinery/door/poddoor))
			if(!door.density || door.operating)
				return null
			shut_door = door
			continue
		var/obj/machinery/door/airlock/airlock = door
		if(istype(airlock) && !airlock.locked && !airlock.welded && airlock.check_access_list(drone.access_card.access))
			return null
	if(!shut_door)
		return null
	for(var/obj/machinery/door_control/button as anything in SSmachines.get_by_type(/obj/machinery/door_control))
		if(button.z != source.z || button.id != shut_door.id_tag || button.normaldoorcontrol || (button.stat & (NOPOWER|BROKEN)))
			continue
		if(button.allowed(drone) && !drone.ignores(button))
			return button
	return null

/// Returns TRUE if the door is in the room or next to it
/datum/engine_job/spare_generator_fuel/proc/on_edge(obj/machinery/door/door, area/room)
	if(get_area(door) == room)
		return TRUE
	for(var/direction in GLOB.cardinal)
		if(get_area(get_step(door, direction)) == room)
			return TRUE
	return FALSE

/datum/engine_job/spare_generator_fuel/is_source(atom/thing)
	return istype(thing, /obj/item/stack/sheet/mineral/plasma) || istype(thing, /obj/structure/closet) || istype(thing, /obj/machinery/door_control)

/// Stays outside the room we're opening the blast doors of
/datum/engine_job/spare_generator_fuel/spot_allowed(turf/spot)
	return !shut_room || get_area(spot) != shut_room

/// Picks the sheets up, opening their crate first if they're in one. Presses the blast door button if they're shut in
/datum/engine_job/spare_generator_fuel/fetch(mob/living/basic/bot/engine_drone/drone, atom/source)
	if(istype(source, /obj/machinery/door_control))
		var/obj/machinery/door_control/button = source
		drone.report("Supermatter: opening the [get_area_name(shut_room, TRUE)] blast doors to get plasma sheets for the spare PACMAN.", once = TRUE)
		button.attack_hand(drone)
		return TRUE
	if(length(drone.carried))
		return FALSE
	var/obj/item/stack/sheet/mineral/plasma/sheets = source
	if(istype(source, /obj/structure/closet))
		var/obj/structure/closet/box = source
		box.open()
		sheets = locate() in get_turf(box)
	if(!istype(sheets) || !isturf(sheets.loc))
		return FALSE
	drone.carry(sheets)
	return TRUE

/datum/engine_job/spare_generator_fuel/wants(mob/living/basic/bot/engine_drone/drone, obj/item/item)
	if(!istype(item, /obj/item/stack/sheet/mineral/plasma))
		return FALSE
	for(var/obj/machinery/power/port_gen/pacman/pacman as anything in get_candidates(drone))
		if(!is_done(pacman))
			return TRUE
	return FALSE

/// Loads the sheets and runs the PACMAN at its highest safe setting
/datum/engine_job/spare_generator_fuel/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/port_gen/pacman/target)
	var/obj/item/stack/sheet/mineral/plasma/fuel = drone.carrying(/obj/item/stack/sheet/mineral/plasma)
	if(fuel)
		var/loaded = min(fuel.amount, target.max_sheets - target.sheets)
		target.sheets += loaded
		fuel.use(loaded)
	if(!target.sheets)
		return FALSE
	target.power_output = target.max_safe_output
	if(!target.active)
		started_at = world.time
	target.active = TRUE
	target.update_icon()
	return TRUE

#undef ENGINE_DRONE_SM_REACH
#undef ENGINE_DRONE_SM_HOT
