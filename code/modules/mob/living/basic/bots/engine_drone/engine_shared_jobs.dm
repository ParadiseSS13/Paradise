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
	var/obj/machinery/power/port_gen/pacman/spare = checklist.spare_generator()
	if(spare?.active)
		// A spare PACMAN we just started takes a moment to get the emitters firing
		var/datum/engine_job/spare_generator_fuel/fuel = checklist.jobs[/datum/engine_job/spare_generator_fuel]
		if(fuel && world.time > fuel.started_at + 30 SECONDS && no_power(drone))
			drone.report("[capitalize(checklist.name)]: the spare PACMAN is running, but the rest of the emitters' grid uses all its power.", once = TRUE)
		return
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
	/// Buttons whose shutters we opened ourselves to get to a job. Shutting those again isn't putting them back
	var/list/opened_by_us = list()

/datum/engine_job/room_shutters/Destroy()
	opened_by_us.Cut()
	return ..()

/datum/engine_job/room_shutters/own_redo(obj/machinery/door_control/target)
	if(target in opened_by_us)
		opened_by_us -= target
		return TRUE
	return ..()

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

/// Returns the power grid the emitters are wired into
/datum/engine_checklist/proc/emitter_grid()
	for(var/obj/machinery/power/emitter/emitter as anything in in_reach(/obj/machinery/power/emitter))
		if(emitter.anchored && emitter.powernet)
			return emitter.powernet
	return null

/// Returns the PACMAN bolted down on the emitters' grid, if there is one
/datum/engine_checklist/proc/spare_generator()
	var/datum/regional_powernet/grid = emitter_grid()
	for(var/obj/machinery/power/port_gen/pacman/pacman in grid?.nodes)
		if(pacman.anchored)
			return pacman
	return null

/// Returns the PACMAN in engineering nearest the engine that nobody is running
/datum/engine_checklist/proc/find_spare_generator(mob/living/basic/bot/engine_drone/drone)
	var/atom/center = scope_center()
	var/obj/machinery/power/port_gen/pacman/best
	for(var/obj/machinery/power/port_gen/pacman/pacman as anything in SSmachines.get_by_type(/obj/machinery/power/port_gen/pacman))
		if(pacman.z != drone.z || pacman.active || pacman.is_broken() || drone.ignores(pacman) || !istype(get_area(pacman), /area/station/engineering))
			continue
		if(!best || get_dist(pacman, center) < get_dist(best, center))
			best = pacman
	return best

/// Returns a free tile on the emitters' cables for a PACMAN, knots first. Otherwise plans a new cable run to one
/datum/engine_checklist/proc/spare_generator_spot(obj/machinery/power/port_gen/pacman/pacman)
	if(spare_spot && !spare_spot.is_blocked_turf(exclude_mobs = TRUE))
		return spare_spot
	spare_spot = null
	spare_route = null
	var/datum/regional_powernet/grid = emitter_grid()
	if(!grid || !scope_center())
		return null
	var/best_distance = INFINITY
	for(var/obj/structure/cable/cable as anything in grid.cables)
		var/turf/spot = get_turf(cable)
		if(!spare_spot_allowed(spot) || spot.density || spot.is_blocked_turf(exclude_mobs = TRUE) || !out_of_the_way(spot))
			continue
		var/distance = get_dist(spot, pacman) + (cable.d1 == NO_DIRECTION ? 0 : 50)
		if(distance < best_distance)
			best_distance = distance
			spare_spot = spot
	if(!spare_spot)
		spare_route = spare_cable_route(grid)
		spare_spot = length(spare_route) ? spare_route[length(spare_route)] : null
	return spare_spot

/// Returns the tiles for a new cable from the emitters' grid to the nearest free spot a spare PACMAN may go on, or null
/datum/engine_checklist/proc/spare_cable_route(datum/regional_powernet/grid)
	var/list/came_from = list()
	var/list/steps = list()
	var/list/queue = list()
	for(var/obj/structure/cable/cable as anything in grid.cables)
		var/turf/start = get_turf(cable)
		if(came_from[start] || !spare_route_allowed(start))
			continue
		var/other_cable = FALSE
		for(var/obj/structure/cable/on_tile in start)
			if(on_tile.powernet != grid)
				other_cable = TRUE
		if(other_cable)
			continue
		came_from[start] = start
		steps[start] = 0
		queue += start
	var/index = 1
	while(index <= length(queue))
		var/turf/current = queue[index]
		index++
		if(steps[current] >= ENGINE_DRONE_MAX_CABLE_RUN)
			continue
		for(var/direction in GLOB.cardinal)
			var/turf/next = get_step(current, direction)
			if(!next || came_from[next] || next.density || !next.can_have_cabling() || (locate(/obj/structure/cable) in next) || !spare_route_allowed(next))
				continue
			came_from[next] = current
			steps[next] = steps[current] + 1
			if(spare_spot_allowed(next) && !next.is_blocked_turf(exclude_mobs = TRUE) && out_of_the_way(next))
				var/list/route = list(next)
				while(came_from[route[1]] != route[1])
					route.Insert(1, came_from[route[1]])
				return route
			queue += next
	return null

/// Returns TRUE if a spare PACMAN may go on this tile
/datum/engine_checklist/proc/spare_spot_allowed(turf/spot)
	return in_engine_room(spot)

/// Returns TRUE if a new cable for a spare PACMAN may run over this tile
/datum/engine_checklist/proc/spare_route_allowed(turf/spot)
	return in_engine_room(spot)

/// Returns TRUE if the emitters may get a spare PACMAN when they lose power. Only until the engine runs by default
/datum/engine_checklist/proc/spare_power_wanted()
	return !running()

/// Returns TRUE if the emitters' grid would run short of power without the running PACMAN
/datum/engine_checklist/proc/spare_power_needed(obj/machinery/power/port_gen/pacman/pacman)
	var/datum/regional_powernet/grid = pacman.powernet
	if(!grid)
		return FALSE
	return grid.available_power - pacman.power_gen * pacman.power_output < grid.power_demand

/// Returns TRUE if a machine on this tile wouldn't block the way through
/datum/engine_checklist/proc/out_of_the_way(turf/spot)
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
	var/obj/machinery/power/port_gen/pacman/placed = checklist.spare_generator()
	if(placed)
		return list(get_turf(placed))
	var/datum/engine_job/emitters/emitters = checklist.jobs[/datum/engine_job/emitters]
	if(!checklist.spare_power_wanted() || !emitters.stuck_without_power(drone))
		return list()
	var/obj/machinery/power/port_gen/pacman/spare = istype(drone.towed, /obj/machinery/power/port_gen/pacman) ? drone.towed : checklist.find_spare_generator(drone)
	if(!spare)
		drone.report("[capitalize(checklist.name)]: the emitters have no power and there's no spare PACMAN in engineering.", once = TRUE)
		return list()
	var/turf/spot = checklist.spare_generator_spot(spare)
	if(!spot)
		drone.report("[capitalize(checklist.name)]: the emitters have no power and there's no free spot on their cables for a PACMAN.", once = TRUE)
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

/// Returns the PACMAN in engineering nearest the engine that nobody is running
/datum/engine_job/spare_generator/find_source(mob/living/basic/bot/engine_drone/drone, turf/target)
	var/obj/machinery/power/port_gen/pacman/best = checklist.find_spare_generator(drone)
	if(!best)
		return null
	drone.report("[capitalize(checklist.name)]: the emitters have no power. Bringing over the PACMAN from [get_area_name(best, TRUE)].", once = TRUE)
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

/// Bolts the PACMAN down on the cable. Runs the new cable first, or ties a knot in the cable that's there
/datum/engine_job/spare_generator/do_work(mob/living/basic/bot/engine_drone/drone, turf/target)
	var/obj/machinery/power/port_gen/pacman/pacman = drone.towed
	if(!istype(pacman) || get_dist(pacman, target) > 2)
		return FALSE
	if(!target.get_cable_node())
		var/list/route = checklist.spare_route
		if(length(route) && route[length(route)] == target)
			if(!lay_route(drone, route))
				checklist.spare_spot = null
				return FALSE
		else if(!tie_knot(target))
			return FALSE
	drone.stop_towing()
	pacman.forceMove(target)
	pacman.anchored = TRUE
	pacman.connect_to_network()
	return TRUE

/// Returns the emitters' cable on this tile
/datum/engine_job/spare_generator/proc/grid_cable(turf/spot)
	var/datum/regional_powernet/grid = checklist.emitter_grid()
	for(var/obj/structure/cable/cable in spot)
		if(cable.powernet == grid)
			return cable
	return null

/// Ties a cable knot into the emitters' cable on this tile. Returns the knot
/datum/engine_job/spare_generator/proc/tie_knot(turf/spot)
	var/obj/structure/cable/old_cable = grid_cable(spot)
	if(!old_cable)
		return null
	return lay_piece(spot, NO_DIRECTION, old_cable.d1 || old_cable.d2, old_cable)

/// Runs a new cable along the route from the emitters' grid, ending in a knot for the PACMAN. Returns TRUE if it worked
/datum/engine_job/spare_generator/proc/lay_route(mob/living/basic/bot/engine_drone/drone, list/route)
	var/turf/start = route[1]
	var/obj/structure/cable/old_cable = grid_cable(start)
	if(!old_cable)
		return FALSE
	for(var/i in 2 to length(route))
		if(locate(/obj/structure/cable) in route[i])
			return FALSE
	drone.report("[capitalize(checklist.name)]: running a new cable for the spare PACMAN to [get_area_name(route[length(route)], TRUE)], out of the engine's reach.", once = TRUE)
	var/first_direction = get_dir(start, route[2])
	if(old_cable.d1 != first_direction && old_cable.d2 != first_direction)
		lay_piece(start, old_cable.d1 ? old_cable.d1 : old_cable.d2, first_direction, old_cable)
	for(var/i in 2 to length(route) - 1)
		lay_piece(route[i], get_dir(route[i], route[i - 1]), get_dir(route[i], route[i + 1]), old_cable)
	var/turf/end = route[length(route)]
	lay_piece(end, NO_DIRECTION, get_dir(end, route[length(route) - 1]), old_cable)
	return TRUE

/// Lays one piece of cable and joins it to the cables it touches, the same way a cable coil does
/datum/engine_job/spare_generator/proc/lay_piece(turf/spot, direction_a, direction_b, obj/structure/cable/look_like)
	var/obj/structure/cable/piece = new look_like.type(spot)
	piece.color = look_like.color
	piece.d1 = min(direction_a, direction_b)
	piece.d2 = max(direction_a, direction_b)
	piece.update_icon()
	var/datum/regional_powernet/new_powernet = new()
	new_powernet.add_cable(piece)
	if(piece.d1)
		piece.merge_connected_networks(piece.d1)
	piece.merge_connected_networks(piece.d2)
	piece.merge_connected_networks_on_turf()
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_CABLE_UPDATED, spot)
	return piece

/// Fuels the spare PACMAN with plasma sheets and switches it on
/datum/engine_job/spare_generator_fuel
	name = "Fuelling the spare PACMAN"
	work_time = 3 SECONDS
	upkeep = TRUE
	/// Room the plasma sheets are shut in while we go open its blast doors
	var/area/shut_room
	/// When we last started the spare PACMAN
	var/started_at = 0

/datum/engine_job/spare_generator_fuel/get_candidates(mob/living/basic/bot/engine_drone/drone)
	if(!checklist.spare_power_wanted())
		return list()
	var/obj/machinery/power/port_gen/pacman/pacman = checklist.spare_generator()
	if(!pacman)
		return list()
	// Once the engine runs, the PACMAN only gets more fuel while the emitters can't do without it
	var/datum/engine_job/emitters/emitters = checklist.jobs[/datum/engine_job/emitters]
	if(checklist.running() && !(pacman.active ? checklist.spare_power_needed(pacman) : emitters.stuck_without_power(drone)))
		return list()
	return list(pacman)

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
		drone.report("[capitalize(checklist.name)]: no plasma sheets in engineering for the spare PACMAN.", once = TRUE)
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
		drone.report("[capitalize(checklist.name)]: opening the [get_area_name(shut_room, TRUE)] blast doors to get plasma sheets for the spare PACMAN.", once = TRUE)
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
