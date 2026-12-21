/obj/item/port_generator
	name = "docking area signaller"
	desc = ABSTRACT_TYPE_DESC
	icon = 'icons/obj/device.dmi'
	icon_state = "gangtool-white"
	new_attack_chain = TRUE

	/// The stationary docking ports this signaller has placed.
	var/list/placed_docks = list()
	/// The ID of the mobile docking port that docks get created for.
	var/shuttleId
	/// The total number of docks that the signaller allows to place.
	var/max_docks = 6
	/// Ignore all rules about placement. Assumes the admin knows what they're doing.
	var/unrestricted = FALSE
	/// Shared between all signallers so that dock IDs never collide.
	var/static/dock_counter = 0

/obj/item/port_generator/examine(mob/user)
	. = ..()
	var/count = max_docks - length(placed_docks)
	var/plural = count > 1
	. += SPAN_NOTICE("There [plural ? "are" : "is"] [count] use[plural ? "s" : ""] left.")
	. += SPAN_NOTICE("<b>Alt-Click</b> to call the ship to an existing docking area.")

/obj/item/port_generator/activate_self(mob/user)
	. = FINISH_ATTACK

	if(..())
		return

	if(is_station_level(user.z) && !unrestricted)
		log_admin("[key_name(user)] attempted to create a [shuttleId] dock in the station's sector at [COORD(user)].")
		to_chat(user, SPAN_NOTICE("New docking areas cannot be designated within the station's sector!"))
		return

	if(is_admin_level(user.z) && !unrestricted)
		log_admin("[key_name(user)] attempted to create a [shuttleId] dock on Centcomm level at [COORD(user)].")
		to_chat(user, SPAN_NOTICE("New docking areas cannot be designated in this sector!"))
		return

	if(is_mining_level(user.z) && !unrestricted)
		log_admin("[key_name(user)] attempted to create a [shuttleId] dock on Lavaland at [COORD(user)].")
		to_chat(user, SPAN_NOTICE("New docking areas cannot be designated planet side!"))
		return

	var/list/docks_per_z = list()
	for(var/obj/placed_dock in placed_docks)
		if(!("[placed_dock.z]" in docks_per_z))
			docks_per_z["[placed_dock.z]"] = 0
		docks_per_z["[placed_dock.z]"]++

	if(docks_per_z["[user.z]"] >= 3 && !unrestricted)
		to_chat(user, SPAN_NOTICE("This sector cannot support any more docking areas!"))
		return

	var/obj/docking_port/mobile/shuttle = select_shuttle(user)
	if(!istype(shuttle))
		to_chat(user, SPAN_WARNING("[src] is not linked to a shuttle."))
		return

	var/list/dir_choices = list("North" = NORTH, "East" = EAST, "South" = SOUTH, "West" = WEST)
	var/dir_choice = tgui_input_list(user, "Select the new docking area orientation.", "Dock Orientation", dir_choices)
	if(!dir_choice)
		to_chat(user, SPAN_NOTICE("Docking placement cancelled."))
		return

	var/dest_dir = dir_choices[dir_choice]
	var/turf/destination = get_step(user.loc, dest_dir)
	var/obj/docking_port/stationary/port = new(destination)
	port.dir = dest_dir
	port.width = shuttle.width
	port.height = shuttle.height
	port.dwidth = shuttle.dwidth
	port.dheight = shuttle.dheight

	// Make sure we properly replace e.g. lavaland turfs
	var/area/destination_area = get_area(destination)
	port.turf_type = destination.baseturf ? destination.baseturf : destination.type
	port.area_type = destination_area.type

	var/min_x = -1
	var/min_y = -1
	var/max_x = -1
	var/max_y = -1
	var/obstructed = FALSE

	var/list/ordered_turfs = port.return_ordered_turfs()
	for(var/turf/T in ordered_turfs)
		min_x = min_x < 0 ? T.x : min(min_x, T.x)
		min_y = min_y < 0 ? T.y : min(min_y, T.y)
		max_x = max_x < 0 ? T.x : max(max_x, T.x)
		max_y = max_y < 0 ? T.y : max(max_y, T.y)
		if(obstructed)
			continue
		if(!isspaceturf(T))
			obstructed = TRUE
			continue
		for(var/obj/O in T.contents)
			if(O != port)
				obstructed = TRUE
				break

	if(min_x <= TRANSITION_BORDER_WEST + 1 || max_x >= TRANSITION_BORDER_EAST - 1)
		to_chat(user, SPAN_NOTICE("Docking space area too close to edge of sector, aborting!"))
		qdel(port, force = TRUE)
		return
	if(min_y <= TRANSITION_BORDER_SOUTH + 1 || max_y >= TRANSITION_BORDER_NORTH - 1)
		to_chat(user, SPAN_NOTICE("Docking space area too close to edge of sector, aborting!"))
		qdel(port, force = TRUE)
		return

	if(obstructed)
		if(!unrestricted)
			to_chat(user, SPAN_NOTICE("Obstruction found in docking space area, aborting!"))
			qdel(port, force = TRUE)
			return
		if(tgui_alert(user, "Warning: The docking area will become [destination.name] when the shuttle leaves, and anything in it will be shuttlecrushed. Place anyway?", "Obstructed Dock", list("Yes", "No")) != "Yes")
			to_chat(user, SPAN_NOTICE("Docking placement cancelled."))
			qdel(port, force = TRUE)
			return

	var/basename = "Docking Port #[length(placed_docks) + 1]"
	var/name = tgui_input_text(user,
		message = "Select the new docking area name.",
		title = "New Dock Name",
		default = basename,
		max_length = 20
	)
	if(!name || QDELETED(shuttle))
		to_chat(user, SPAN_NOTICE("Docking placement cancelled."))
		qdel(port, force = TRUE)
		return

	placed_docks += port

	port.name = name
	port.id = "[shuttle.id]_custom_[++dock_counter]"
	port.register()

	for(var/obj/machinery/computer/shuttle/S in SSmachines.get_by_type(/obj/machinery/computer/shuttle))
		if(shuttle.id in S.shuttleIds)
			LAZYADD(S.possibleDestinations2[shuttle.id], port.id)

	log_admin("[key_name(user)] created a [shuttle.id] dock named '[name]' at [COORD(port)].")
	to_chat(user, SPAN_NOTICE("Landing zone set."))

/// Returns the shuttle new docks should be made for, or null to abort.
/obj/item/port_generator/proc/select_shuttle(mob/user)
	return SSshuttle.getShuttle(shuttleId)

/// The IDs of the docks this signaller can send its shuttle to.
/obj/item/port_generator/proc/get_destinations()
	. = list()
	if(!shuttleId)
		return
	for(var/obj/docking_port/stationary/port in placed_docks)
		if(findtext(port.id, "[shuttleId]_custom_") == 1)
			. |= port.id
	for(var/obj/machinery/computer/shuttle/S in SSmachines.get_by_type(/obj/machinery/computer/shuttle))
		if(shuttleId in S.shuttleIds)
			var/list/console_destinations = S.possibleDestinations2[shuttleId]
			if(console_destinations)
				. |= console_destinations

/obj/item/port_generator/AltClick(mob/user, modifiers)
	ui_interact(user)

/obj/item/port_generator/ui_state(mob/user)
	return GLOB.default_state

/obj/item/port_generator/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ShuttleConsole", name)
		ui.open()

/// Pretty much a straight copy-paste of [/obj/machinery/computer/shuttle/proc/ui_data].
/// Yes it could be refactored but tearing all of the "make the shuttle move" code out of
/// the console whose job it is to exclusively do that is unsurprisingly messy.
/obj/item/port_generator/ui_data(mob/user)
	var/list/data = list()
	data["shuttle_id"] = shuttleId
	var/obj/docking_port/mobile/M = shuttleId ? SSshuttle.getShuttle(shuttleId) : null
	data["status"] = M ? M.getStatusText() : null
	data["shuttle_name"] = M ? M.name : "Unknown"
	if(M)
		data["shuttle"] = TRUE	//this should just be boolean, right?
		var/list/docking_ports = list()
		data["docking_ports"] = docking_ports
		var/list/destinations = get_destinations()
		for(var/obj/docking_port/stationary/S in SSshuttle.stationary_docking_ports)
			if(!(S.id in destinations))
				continue
			if(!M.check_dock(S))
				continue
			docking_ports[++docking_ports.len] = list("name" = S.name, "id" = S.id)
		data["docking_ports_len"] = length(docking_ports)
	return list("shuttles" = list(data))

/// Pretty much a straight copy-paste of [/obj/machinery/computer/shuttle/proc/ui_act].
/// Yes it could be refactored but tearing all of the "make the shuttle move" code out of
/// the console whose job it is to exclusively do that is unsurprisingly messy.
/obj/item/port_generator/ui_act(action, params)
	if(..())	//we can't actually interact, so no action
		return TRUE
	if(!allowed(usr))
		to_chat(usr, SPAN_DANGER("Access denied."))
		return TRUE
	if(action == "move")
		if(!shuttleId || params["shuttle"] != shuttleId)
			message_admins("[SPAN_BOLDANNOUNCEOOC("EXPLOIT:")] [ADMIN_LOOKUPFLW(usr)] attempted to move a shuttle that [src] isn't linked to! [ADMIN_COORDJMP(src)]")
			return
		var/destination = params["move"]
		if(!(destination in get_destinations()))
			message_admins("[SPAN_BOLDANNOUNCEOOC("EXPLOIT:")] [ADMIN_LOOKUPFLW(usr)] attempted to move [src] to an invalid location! [ADMIN_COORDJMP(src)]")
			return
		switch(SSshuttle.moveShuttle(shuttleId, destination, TRUE, usr))
			if(0)
				atom_say("Shuttle en route.")
				usr.create_log(MISC_LOG, "used [src] to call the [shuttleId] shuttle")
				add_fingerprint(usr)
				return TRUE
			if(1)
				to_chat(usr, SPAN_WARNING("Invalid shuttle requested."))
			if(2)
				to_chat(usr, SPAN_NOTICE("Unable to comply."))
			if(3)
				atom_say("Shuttle is regenerating fuel. Please wait...")
			if(4)
				atom_say("Shuttle is currently en-route. The shuttle cannot be rerouted at this time.")
			if(5)
				atom_say("Shuttle is currently departing. Please wait...")

/obj/item/port_generator/whiteship
	desc = "A signaling device for the NT expeditionary vessel, used to designate new docking areas."
	shuttleId = "whiteship"

/// Admin version of the port generator.
/// Ignores most restrictions on docking port placement and allows the
/// admin to choose the shuttle to create new docks for.
/obj/item/port_generator/admin
	name = "admin docking area signaller"
	desc = "Use this to dynamically place docking ports for shuttles."
	unrestricted = TRUE

/obj/item/port_generator/admin/examine(mob/user)
	. = ..()
	. += SPAN_NOTICE("Currently linked to: [shuttleId || "nothing"].")

/obj/item/port_generator/admin/select_shuttle(mob/user)
	var/list/shuttles = list()
	var/selected
	for(var/obj/docking_port/mobile/M in SSshuttle.mobile_docking_ports)
		var/key = "[M.name] ([M.id])"
		shuttles[key] = M
		if(M.id == shuttleId)
			selected = key

	if(!length(shuttles))
		return

	var/choice = tgui_input_list(user, "Select the shuttle to create a dock for.", "Shuttle Selection", shuttles, selected)
	var/obj/docking_port/mobile/chosen = shuttles[choice]
	if(!choice || QDELETED(chosen))
		return

	shuttleId = chosen.id
	return chosen
