/datum/ui_module/general_prefences
	name = "General Preferences"

/datum/ui_module/general_prefences/ui_state(mob/user)
	return GLOB.always_state

/datum/ui_module/general_prefences/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "GeneralPreferences", name)
		ui.open()

/datum/ui_module/general_prefences/ui_static_data(mob/user)
	var/list/data = list()

	// Lookup lists to make our life easier.
	var/static/list/pref_toggles_by_category = list()
	if(!pref_toggles_by_category)
		for(var/toggle_type in GLOB.preference_toggles)
			var/datum/preference_toggle/toggle = GLOB.preference_toggles[toggle_type]
			pref_toggles_by_category["[toggle.preftoggle_category]"] += list(toggle)
	/*
	name: string;
	description: string;
	uid: string;
	enabled: boolean | null;
	*/
	for(var/toggle_category in GLOB.preference_toggle_groups)
		for(var/datum/preference_toggle/toggle in pref_toggles_by_category["[GLOB.preference_toggle_groups[toggle_category]]"])
			var/list/perf_data = list(
				"name" = toggle.name,
				"description" = toggle.description,
				"uid" = toggle.UID(),
				"enabled" = toggle.get_toggle(user.client),
				"locked" = !check_rights(toggle.rights_required, FALSE, user))

			switch(toggle.preftoggle_category)
				if(PREFTOGGLE_CATEGORY_GENERAL)
					data["perfsGeneral"] += list(perf_data)
				if(PREFTOGGLE_CATEGORY_LIVING)
					data["perfsLiving"] += list(perf_data)
				if(PREFTOGGLE_CATEGORY_GHOST)
					data["perfsGhost"] += list(perf_data)
				if(PREFTOGGLE_CATEGORY_ADMIN)
					data["perfsAdmin"] += list(perf_data)

	return data


/datum/ui_module/general_prefences/ui_data(mob/user)
	var/list/data = list()

	return data

/datum/ui_module/general_prefences/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return

	switch(action)
		if("undo")
		if("save")
		if("reset")
		if("toggle")

	/*
	dat += "<div align='center'><b>Preference Toggles:&nbsp;</b>"

	dat += "<table align='center' width='100%'>
	// Lookup lists to make our life easier
	var/static/list/pref_toggles_by_category
	if(!pref_toggles_by_category)
		pref_toggles_by_category = list()
		for(var/toggle_type in GLOB.preference_toggles)
			var/datum/preference_toggle/toggle = GLOB.preference_toggles[toggle_type]
			pref_toggles_by_category["[toggle.preftoggle_category]"] += list(toggle)

	for(var/category in GLOB.preference_toggle_groups)
		dat += "<tr><td colspan=4><hr></td></tr>"
		dat += "<tr><td colspan=3><h2>[category]</h2></td></tr>"
		for(var/datum/preference_toggle/toggle as anything in pref_toggles_by_category["[GLOB.preference_toggle_groups[category]]"])
			dat += "<tr>"
			dat += "<td style='width: 25%'>[toggle.name]</td>"
			dat += "<td style='width: 45%'>[toggle.description]</td>"
			if(toggle.preftoggle_category == PREFTOGGLE_CATEGORY_ADMIN)
				if(!check_rights(toggle.rights_required, 0, (user)))
					dat += "<td style='width: 20%'><b>Admin Restricted.</b></td>"
					dat += "</tr>"
					continue
			switch(toggle.preftoggle_toggle)
				if(PREFTOGGLE_SPECIAL)
					dat += "<td style='width: 20%'><a href='byond://?_src_=prefs;preference=preference_toggles;toggle=[toggle.UID()];'>Adjust</a></td>"
				if(PREFTOGGLE_TOGGLE1)
					dat += "<td style='width: 20%'><a href='byond://?_src_=prefs;preference=preference_toggles;toggle=[toggle.UID()];'>[(toggles & toggle.preftoggle_bitflag) ? SPAN_GOOD("Enabled") : SPAN_BAD("Disabled")]</a></td>"
				if(PREFTOGGLE_TOGGLE2)
					dat += "<td style='width: 20%'><a href='byond://?_src_=prefs;preference=preference_toggles;toggle=[toggle.UID()];'>[(toggles2 & toggle.preftoggle_bitflag) ? SPAN_GOOD("Enabled") : SPAN_BAD("Disabled")]</a></td>"
				if(PREFTOGGLE_TOGGLE3)
					dat += "<td style='width: 20%'><a href='byond://?_src_=prefs;preference=preference_toggles;toggle=[toggle.UID()];'>[(toggles3 & toggle.preftoggle_bitflag) ? SPAN_GOOD("Enabled") : SPAN_BAD("Disabled")]</a></td>"
				if(PREFTOGGLE_SOUND)
					dat += "<td style='width: 20%'><a href='byond://?_src_=prefs;preference=preference_toggles;toggle=[toggle.UID()];'>[(sound & toggle.preftoggle_bitflag) ? SPAN_GOOD("Enabled") : SPAN_BAD("Disabled")]</a></td>"
				if(PREFTOGGLE_LIGHT)
					dat += "<td style='width: 20%'><a href='byond://?_src_=prefs;preference=preference_toggles;toggle=[toggle.UID()];'>[(light & toggle.preftoggle_bitflag) ? SPAN_GOOD("Enabled") : SPAN_BAD("Disabled")]</a></td>"
			dat += "</tr>"
		dat += "<tr><td colspan=4><br></td></tr>"
	*/
