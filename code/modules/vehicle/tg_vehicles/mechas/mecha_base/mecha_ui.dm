/obj/tgvehicle/sealed/mecha/ui_state(mob/user)
	return GLOB.default_state

/obj/tgvehicle/sealed/mecha/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MechaStat", name)
		ui.open()

/obj/tgvehicle/sealed/mecha/ui_data(mob/user)
	var/list/data = list()
	var/list/temp_drivers = return_drivers()
	var/mob/living/M = temp_drivers[1]
	data["primary_occupant"] = "[M]"
	data["occupant_job"] = "No Job"
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		data["occupant_job"] = H.get_assignment("Unknown", "No Job", FALSE)

	data["chassis_name"] = name
	data["integrity"] = obj_integrity * 100 / max_integrity

	data["dna"] = dna ? dna : FALSE

	data["cell"] = cell ? get_charge() * 100 / get_max_charge() : FALSE

	data["tank_mode"] = use_internal_tank
	data["tank_pressure"] = "[internal_tank.return_pressure()] kPa"
	data["tank_temperature"] = "[internal_tank.return_temperature()] K | [internal_tank.return_temperature() - T0C] C"
	data["cabin_pressure"] = "[cabin_air.return_pressure()] kPa"
	data["cabin_temperature"] = "[cabin_air.temperature()] K | [cabin_air.temperature() - T0C] C"
	data["air_connector"] = connected_port ? TRUE : FALSE

	data["lights"] = headlights_toggle

	data["radio_mic"] = radio.broadcasting
	data["radio_speak"] = radio.listening
	data["radio_freq"] = radio.frequency
	data["radio_freq_min"] = radio.freerange ? RADIO_LOW_FREQ : PUBLIC_LOW_FREQ
	data["radio_freq_min"] = radio.freerange ? RADIO_HIGH_FREQ : PUBLIC_HIGH_FREQ
	data["radio_can_reset"] = radio.frequency == initial(radio.frequency) ? FALSE : TRUE
	data["radio_freqlock"] = radio.freqlock

	data["maint"] = maint_access
	data["id"] = id_access

	var/list/equip_info = list()
	var/pos = 1
	for(var/obj/item/mecha_parts/mecha_equipment/ME in equipment)
		var/list/info = list()
		info["name"] = ME.name
		info["ready"] = ME.equip_ready ? "Ready" : "Not Ready"
		info["pos"] = pos
		pos++
		info["type"] = ME.selectable ? "Active" : "Passive"
		info["energy_drain"] = ME.energy_drain
		var/proj_cost = 0
		if(istype(ME, /obj/item/mecha_parts/mecha_equipment/weapon))
			var/obj/item/mecha_parts/mecha_equipment/weapon/W = ME
			proj_cost = W.projectile_energy_cost
		info["projectile_energy_cost"] = proj_cost
		info["extra_info"] = ME.get_equip_info() ? ME.get_equip_info() : "N/A"
		info["can_rearm"] = ME.can_rearm
		equip_info[++equip_info.len] = info

	data["equip_info"] = equip_info
	test = equip_info

	data["ui_theme"] = ui_theme
	data["ui_theme_ic"] = ui_theme_ic
	var/list/ui_styles = list()
	for(var/i in possible_themes)
		ui_styles += i
	data["ui_styles"] = ui_styles

	data["logs"] = log

	return data

/obj/tgvehicle/sealed/mecha/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	switch(action)
		if("rename")
			var/new_name = tgui_input_text(usr, "Choose new exosuit name", "Rename exosuit", name, MAX_NAME_LEN)
			if(new_name && trim(new_name))
				name = new_name
		if("b_dna")
			sample_dna()
		if("b_tank")
			toggle_tank()
		if("b_connector")
			toggle_connector()
		if("b_lights")
			toggle_headlights()
		if("b_mic")
			radio.broadcasting = !radio.broadcasting
		if("b_speak")
			radio.listening = !radio.listening
		if("b_freq")
			if(radio.freqlock)
				return
			var/tune = isnum(params["tune"]) ? params["tune"] : text2num(params["tune"])
			var/adjust = isnum(params["adjust"]) ? params["adjust"] : text2num(params["adjust"])
			if(tune == "reset")
				tune = initial(radio.frequency)
			else if(adjust)
				tune = radio.frequency + adjust * 10
			else if(!isnull(tune))
				tune = tune * 10
			else
				return
			radio.set_frequency(sanitize_frequency(tune, radio.freerange))
		if("b_maint")
			maint_access = !maint_access
		if("b_id")
			id_access = !id_access
		if("b_theme")
			var/selected_theme = params["style"]
			ui_theme = possible_themes[selected_theme]
			handle_ui_theme()
		if("e_rearm")
			var/equip_pos = params["position"]
			if(!equip_pos || !isnum(equip_pos))
				return
			var/obj/item/mecha_parts/mecha_equipment/ME = equipment[equip_pos]
			ME.rearm()
		if("e_detach")
			var/equip_pos = params["position"]
			if(!equip_pos || !isnum(equip_pos))
				return
			var/obj/item/mecha_parts/mecha_equipment/ME = equipment[equip_pos]
			ME.detach()
