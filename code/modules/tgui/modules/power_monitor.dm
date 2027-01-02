/datum/ui_module/power_monitor
	name = "Power monitor"
	var/select_monitor = FALSE
	var/obj/machinery/computer/monitor/powermonitor
	var/alist/assoc_cache_data = alist()

/datum/ui_module/power_monitor/digital
	select_monitor = TRUE

/datum/ui_module/power_monitor/New()
	..()
	if(!select_monitor)
		powermonitor = ui_host()

/datum/ui_module/power_monitor/ui_state(mob/user)
	return GLOB.default_state

/datum/ui_module/power_monitor/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PowerMonitor", name)
		ui.open()

/datum/ui_module/power_monitor/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/nanomaps)
	)

/datum/ui_module/power_monitor/ui_data(mob/user)
	var/list/data = list()

	// Sanity check
	if(QDELETED(powermonitor))
		powermonitor = null

	data["powermonitor"] = powermonitor
	if(select_monitor)
		data["select_monitor"] = TRUE
		data["powermonitors"] = GLOB.powermonitor_repository.powermonitor_data()

	if(powermonitor)
		if(select_monitor && (powermonitor.stat & (NOPOWER|BROKEN)))
			powermonitor = null
			return
		if(powermonitor.powernet)
			data["poweravail"] = DisplayPower(powermonitor.powernet.smoothed_available_power)
			data["powerdemand"] = DisplayPower(powermonitor.powernet.smoothed_demand)
			data["history"] = powermonitor.history
			data["display_data"] = get_data(powermonitor.powernet)
			data["no_powernet"] = FALSE
		else
			data["no_powernet"] = TRUE

	return data

/datum/ui_module/power_monitor/proc/get_data(datum/regional_powernet/powernet)
	var/list/ret_list = alist()
	ret_list["load"] = alist()
	ret_list["load"]["apcs"] = list()
	ret_list["load"]["storage"] = list()
	ret_list["load"]["other"] = list()

	ret_list["supply"] = alist()
	ret_list["supply"]["gens"] = list()
	ret_list["supply"]["storage"] = list()
	ret_list["supply"]["other"] = list()

	var/powernet_uid = powernet.UID()

	var/datum/cache_entry/cache_entry

	if(powernet_uid in assoc_cache_data)
		cache_entry = assoc_cache_data[powernet_uid]
	else
		cache_entry = new/datum/cache_entry
		assoc_cache_data[powernet_uid] = cache_entry

	if(world.time < cache_entry.timestamp)
		return cache_entry.data

	if(powernet)
		for(var/obj/machinery/power/P in powernet.nodes)
			// This matters because I rescope it further down
			var/obj/machinery/power/target_object = P

			// First do SMESs - because these will have different values depending on if its the terminal or the SMES itself
			if(istype(P, /obj/machinery/power/smes))
				// Dont send hidden data
				if(P.powermon_cat == POWERMON_DEVICE_CAT_HLOD || P.powermon_cat == POWERMON_DEVICE_CAT_HSUP || P.powermon_class == POWERMON_DEVICE_CLASS_HDDN)
					continue

				var/obj/machinery/power/smes/S = P

				// These are SMESs supplying things
				ret_list["supply"]["storage"] += list(alist(
					"uid" = S.UID(),
					"name" = "[S.name] ([get_area_name(S)])",
					"x" = S.x,
					"y" = S.y,
					"inputEnabled" = S.input_attempt,
					"inputLevel" = S.input_level,
					"outputEnabled" = S.output_attempt,
					"outputLevel" = S.output_level,
					"chargeLevel" = round(S.charge / S.capacity)
				))
				continue

			else if(istype(P, /obj/machinery/power/terminal))
				var/obj/machinery/power/terminal/T = P
				if(istype(T.master, /obj/machinery/power))
					target_object = T.master
				else
					target_object = null

			if(target_object == null)
				continue

			// Dont send hidden data
			if(target_object.powermon_cat == POWERMON_DEVICE_CAT_HLOD || target_object.powermon_cat == POWERMON_DEVICE_CAT_HSUP || target_object.powermon_class == POWERMON_DEVICE_CLASS_HDDN)
				continue

			if(target_object.powermon_cat == POWERMON_DEVICE_CAT_LOAD)
				// Here comes all the custom type setting for typescript to be happy
				// Fucking hate that thing
				if(istype(target_object, /obj/machinery/power/apc))
					var/obj/machinery/power/apc/A = target_object

					// Mapped to TGUI constants
					var/static/list/status_responses = list("Off","AOff","On","AOn")
					var/static/list/charge_responses = list("N","C","F")

					ret_list["load"]["apcs"] += list(alist(
						"equipment" = status_responses[A.equipment_channel + 1],
						"equipmentLoad" = round(A.last_used_equipment, 1),
						"lighting" = status_responses[A.lighting_channel + 1],
						"lightingLoad" = round(A.last_used_lighting, 1),
						"environment" = status_responses[A.environment_channel + 1],
						"environmentLoad" = round(A.last_used_environment, 1),
						"totalLoad" = round(A.last_used_total, 1),
						"cellPct" = A.cell ? round(A.cell.percent(), 1) : 0,
						"cellStatus" = A.cell ? charge_responses[A.charging + 1] : "N",
						"name" = A.name,
						"x" = A.x,
						"y" = A.y,
						"uid" = A.UID(),
					))

				else if(istype(target_object, /obj/machinery/power/smes))
					var/obj/machinery/power/smes/S = target_object

					ret_list["load"]["storage"] += list(alist(
						"uid" = S.UID(),
						"name" = "[S.name] ([get_area_name(S)])",
						"x" = S.x,
						"y" = S.y,
						"inputEnabled" = S.input_attempt,
						"inputLevel" = S.input_level,
						"outputEnabled" = S.output_attempt,
						"outputLevel" = S.output_level,
						"chargeLevel" = round((S.charge / S.capacity) * 100)
					))

				else // Other loads
					ret_list["load"]["other"] += list(alist(
						"uid" = target_object.UID(),
						"name" = "[target_object.name] ([get_area_name(target_object)])",
						"x" = target_object.x,
						"y" = target_object.y,
						"status" = target_object.powermon_status()
					))


			// Supply devices
			if(target_object.powermon_cat == POWERMON_DEVICE_CAT_SUPP)
				// These will just be name and status so we can do that easily
				var/destination_list = (target_object.powermon_class == POWERMON_DEVICE_CLASS_GENS ? "gens" : "other")
				ret_list["supply"][destination_list] += list(alist(
					"uid" = target_object.UID(),
					"name" = "[target_object.name] ([get_area_name(target_object)])",
					"x" = target_object.x,
					"y" = target_object.y,
					"status" = target_object.powermon_status()
				))

	cache_entry.timestamp = world.time + 10 SECONDS
	cache_entry.data = ret_list
	return ret_list


/datum/ui_module/power_monitor/ui_act(action, list/params)
	if(..())
		return

	// Dont allow people to break regular ones
	if(!select_monitor)
		return

	. = TRUE
	switch(action)
		if("selectmonitor")
			powermonitor = locateUID(params["selectmonitor"])
			powermonitor.powernet = powermonitor.find_powernet() // Refresh the powernet of the monitor

		if("return")
			powermonitor = null
