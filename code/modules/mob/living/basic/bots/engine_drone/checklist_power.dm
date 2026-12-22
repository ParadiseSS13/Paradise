/// How often to look for missing solar cables
#define ENGINE_DRONE_SOLAR_REFRESH (10 SECONDS)

/// Sets up the engineering SMES units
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

/// Wires up the station's solar arrays and sets them to track the sun
/datum/engine_checklist/solars
	name = "solars"
	// Before the singularity room, where the drone shuts itself in behind the radiation shutters
	order = 28
	is_engine = FALSE
	job_types = list(
		/datum/engine_job/solar_cables,
		/datum/engine_job/solar_track,
	)

/datum/engine_checklist/solars/present(mob/living/basic/bot/engine_drone/drone)
	return length(consoles(drone))

/// Returns the working solar consoles on the drone's z-level, nearest the drone first
/datum/engine_checklist/solars/proc/consoles(mob/living/basic/bot/engine_drone/drone)
	var/list/found = list()
	for(var/obj/machinery/power/solar_control/console as anything in SSsun.solars)
		if(console.z == drone.z && !(console.stat & BROKEN))
			found += console
	return engine_drone_nearest_first(found, drone)

/// Reports consoles with no power, or with no tracker once there are no cables left to lay
/datum/engine_checklist/solars/report_stall(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_job/solar_cables/cables = jobs[/datum/engine_job/solar_cables]
	var/still_wiring = cables.has_work(drone)
	for(var/obj/machinery/power/solar_control/console as anything in consoles(drone))
		if(console.stat & NOPOWER)
			drone.report("Solars: the console in [get_area_name(console, TRUE)] has no power.", once = TRUE)
		else if(!console.connected_tracker && !still_wiring)
			drone.report("Solars: I can't find a tracker for the console in [get_area_name(console, TRUE)].", once = TRUE)

/// Runs the missing cables between a solar console, its panels and its tracker
/datum/engine_job/solar_cables
	name = "Wiring the solars"
	/// Assoc list of a tile to work at to the cable route it's on. One route per console at a time
	var/list/routes = list()
	/// When we last looked for missing cables
	var/routes_time = -INFINITY

/datum/engine_job/solar_cables/Destroy()
	routes.Cut()
	return ..()

/datum/engine_job/solar_cables/get_candidates(mob/living/basic/bot/engine_drone/drone)
	if(world.time < routes_time + ENGINE_DRONE_SOLAR_REFRESH)
		return assoc_to_keys(routes)
	routes_time = world.time
	routes = list()
	var/datum/engine_checklist/solars/solars = checklist
	for(var/obj/machinery/power/solar_control/console as anything in solars.consoles(drone))
		var/list/route = find_route(console)
		if(route)
			routes[route[2]] = route
	return assoc_to_keys(routes)

/datum/engine_job/solar_cables/is_done(turf/target)
	return !routes[target]

/datum/engine_job/solar_cables/undone_report(turf/target)
	return "there's a cable missing in [get_area_name(target, TRUE)]"

/datum/engine_job/solar_cables/do_work(mob/living/basic/bot/engine_drone/drone, turf/target)
	var/list/route = routes[target]
	// Look for the next missing cable right after this one
	routes_time = -INFINITY
	var/turf/end = route[length(route)]
	var/obj/structure/cable/first_cable = locate() in route[1]
	var/obj/structure/cable/last_cable = locate() in end
	if(!first_cable || !last_cable)
		return FALSE
	for(var/i in 2 to length(route) - 1)
		if(locate(/obj/structure/cable) in route[i])
			return FALSE
	for(var/i in 2 to length(route) - 1)
		cover_lattice(route[i])
	lay_cable(route, first_cable)
	join_cable(end, get_dir(end, route[length(route) - 1]), last_cable)
	playsound(target, 'sound/items/deconstruct.ogg', 50, TRUE)
	routes -= target
	return TRUE

/// Turns bare lattice into a catwalk so it can hold a cable
/datum/engine_job/solar_cables/proc/cover_lattice(turf/spot)
	if(spot.can_have_cabling())
		return
	var/obj/structure/lattice/lattice = locate() in spot
	qdel(lattice)
	new /obj/structure/lattice/catwalk(spot)

/// Returns the shortest route from the console's cables to a panel or tracker cable it isn't joined to, or null.
/// The first and last tiles already have a cable on them
/datum/engine_job/solar_cables/proc/find_route(obj/machinery/power/solar_control/console)
	var/datum/regional_powernet/net = console.powernet
	if(!net)
		return
	var/list/came_from = list()
	var/list/queue = list()
	for(var/obj/structure/cable/cable as anything in net.cables)
		var/turf/start = get_turf(cable)
		if(came_from[start] || !route_allowed(start, console) || has_other_net(start, net))
			continue
		came_from[start] = start
		queue += start
	var/index = 1
	while(index <= length(queue))
		var/turf/current = queue[index]
		index++
		for(var/direction in GLOB.cardinal)
			var/turf/next = get_step(current, direction)
			if(!next || came_from[next] || !route_allowed(next, console))
				continue
			var/obj/structure/cable/cable = locate() in next
			if(cable)
				if(!is_solar_net(cable.powernet) || has_other_net(next, cable.powernet))
					continue
				var/list/route = list(current, next)
				while(came_from[route[1]] != route[1])
					route.Insert(1, came_from[route[1]])
				return route
			if(next.density || !(next.can_have_cabling() || (locate(/obj/structure/lattice) in next)))
				continue
			came_from[next] = current
			queue += next

/// Returns TRUE if a cable for this console's solars may go on the tile
/datum/engine_job/solar_cables/proc/route_allowed(turf/spot, obj/machinery/power/solar_control/console)
	if(get_dist(spot, console) > SOLAR_MACHINERY_MAX_DIST)
		return FALSE
	var/area/spot_area = get_area(spot)
	return spot_area == get_area(console) || istype(spot_area, /area/station/engineering/solar)

/// Returns TRUE if the tile has a cable from another powernet on it
/datum/engine_job/solar_cables/proc/has_other_net(turf/spot, datum/regional_powernet/net)
	for(var/obj/structure/cable/cable in spot)
		if(cable.powernet != net)
			return TRUE
	return FALSE

/// Returns TRUE if the powernet only has panels and trackers on it. Keeps us off the station's grid
/datum/engine_job/solar_cables/proc/is_solar_net(datum/regional_powernet/net)
	if(!net)
		return FALSE
	for(var/obj/machinery/power/machine as anything in net.nodes)
		if(!istype(machine, /obj/machinery/power/solar) && !istype(machine, /obj/machinery/power/tracker))
			return FALSE
	return TRUE

/// Sets each solar console to auto tracking
/datum/engine_job/solar_track
	name = "Setting the solars to track the sun"
	work_time = 1 SECONDS

/// Powered solar consoles on the drone's z-level with a tracker wired in
/datum/engine_job/solar_track/get_candidates(mob/living/basic/bot/engine_drone/drone)
	. = list()
	var/datum/engine_checklist/solars/solars = checklist
	for(var/obj/machinery/power/solar_control/console as anything in solars.consoles(drone))
		if(console.stat & NOPOWER)
			continue
		if(console.connected_tracker || (locate(/obj/machinery/power/tracker) in console.powernet?.nodes))
			. += console

/// Done once it tracks the sun and has every panel on its cables
/datum/engine_job/solar_track/is_done(obj/machinery/power/solar_control/target)
	if(target.track != TRACKER_AUTO || !target.connected_tracker)
		return FALSE
	for(var/obj/machinery/power/solar/panel in target.powernet?.nodes)
		if(!panel.control && !(panel.stat & BROKEN) && get_dist(panel, target) <= SOLAR_MACHINERY_MAX_DIST)
			return FALSE
	return TRUE

/datum/engine_job/solar_track/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/solar_control/target)
	target.search_for_connected()
	target.track = TRACKER_AUTO
	if(!target.connected_tracker)
		return FALSE
	target.connected_tracker.modify_angle(SSsun.angle)
	target.set_panels(target.cdir)
	return TRUE

#undef ENGINE_DRONE_SOLAR_REFRESH
