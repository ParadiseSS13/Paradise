GLOBAL_LIST_EMPTY(perfs_tgui_info)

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
	data["allPerfs"] = GLOB.perfs_tgui_info

	return data

/datum/ui_module/general_prefences/ui_data(mob/user)
	var/list/data = list()

	/*
	name: string;
	description: string;
	path: string;
	locked: boolean;
	category: number;
	special: boolean;
	*/
	var/list/selected_perfs = list()
	var/list/locked_perfs = list()
	var/datum/preferences/pref = user.client.prefs
	for(var/datum/preference_toggle/toggle as anything in GLOB.preference_toggles)
		if(toggle.preftoggle_category == PREFTOGGLE_CATEGORY_ADMIN)
			if(!check_rights(toggle.rights_required, 0, user))
				locked_perfs += toggle
		switch(toggle.preftoggle_toggle)
			if(PREFTOGGLE_SPECIAL)
				continue
			if(PREFTOGGLE_TOGGLE1)
				if(pref.toggles & toggle.preftoggle_bitflag)
					selected_perfs += toggle
			if(PREFTOGGLE_TOGGLE2)
				if(pref.toggles2 & toggle.preftoggle_bitflag)
					selected_perfs += toggle
			if(PREFTOGGLE_TOGGLE3)
				if(pref.toggles3 & toggle.preftoggle_bitflag)
					selected_perfs += toggle
			if(PREFTOGGLE_SOUND)
				if(pref.sound & toggle.preftoggle_bitflag)
					selected_perfs += toggle
			if(PREFTOGGLE_LIGHT)
				if(pref.light & toggle.preftoggle_bitflag)
					selected_perfs += toggle

	data["lockedPerfs"] = locked_perfs
	data["selectedPerfs"] = selected_perfs

	return data

/datum/ui_module/general_prefences/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return

	switch(action)
		if("undo")
		if("save")
		if("reset")
		if("toggle")
			var/toggle_path = params["path"]
			if(!istype(toggle_path, /datum/preference_toggle))
				to_chat(ui.user, SPAN_ALERT("uh oh something went wrong please Ahelp or file a bug report, decrypt action."))
				return
			var/datum/preference_toggle/toggle = toggle_path
			if(!check_rights(toggle.rights_required, 0, ui.user))
				to_chat(ui.user, SPAN_ALERT("You do not have the required rights to do that."))
				return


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
