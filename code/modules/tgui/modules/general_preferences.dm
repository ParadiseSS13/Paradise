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

	var/client/client = ui.user.client
	switch(action)
		if("save")
			var/datum/preferences/pref = client.prefs
			pref.save_preferences(client)
			pref.active_character.save(client)

		if("toggle")
			var/toggle_path = text2path(params["path"])
			var/datum/preference_toggle/toggle = new toggle_path
			if(!istype(toggle, /datum/preference_toggle))
				to_chat(ui.user, SPAN_ALERT("uh oh something went wrong please Ahelp or file a bug report, toggle action."))
				return
			if(!check_rights(toggle.rights_required, FALSE, ui.user))
				to_chat(ui.user, SPAN_ALERT("You do not have the required rights to do that."))
				return
			toggle.set_toggles(client)
