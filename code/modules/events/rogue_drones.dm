/datum/event/rogue_drone
	name = "Rogue Drones"
	role_weights = list(ASSIGNMENT_SECURITY = 2)
	role_requirements = list(ASSIGNMENT_SECURITY = 1)
	startWhen = 10
	nominal_severity = EVENT_LEVEL_MODERATE
	var/num_spawned

/datum/event/rogue_drone/start()
	var/list/possible_spawns = list()
	for(var/thing in GLOB.carplist)
		possible_spawns.Add(thing)

	for(var/i = 0, i < num_spawned, i++)
		new /mob/living/basic/malf_drone(get_turf(pick(possible_spawns)))


/datum/event/rogue_drone/announce()
	var/msg
	num_spawned = rand(2, 12)
	if(prob(50)) //50% chance to be accurate
		msg = "A combat drone wing operating out of the NSV Icarus has failed to return from a sweep of this sector. If any of the [num_spawned] missing drones are sighted, approach with caution."
	else if(prob(50)) //25% chance to have a minor error
		var/approximation = clamp(num_spawned + rand(-1, 1), 2, 12)
		msg = "Contact has been lost with a combat drone wing operating out of the NSV Icarus. An estimated [approximation] drones have gone missing."
	else //25% chance to not know how many there are
		msg = "Unidentified hackers have targeted a combat drone wing deployed from the NSV Icarus. An unknown number of drones escaped. Be advised."
	GLOB.minor_announcement.Announce(msg, "Rogue drone alert")
