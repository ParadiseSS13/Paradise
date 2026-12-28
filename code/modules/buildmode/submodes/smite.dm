/datum/buildmode_mode/smite
	key = "smite"
	var/datum/admin_smite/selected_smite

/datum/buildmode_mode/smite/Destroy()
	selected_smite = null
	return ..()

/datum/buildmode_mode/smite/show_help(mob/user)
	to_chat(user, SPAN_NOTICE("***********************************************************"))
	to_chat(user, SPAN_NOTICE("Right Mouse Button on buildmode button = Select smite to use."))
	to_chat(user, SPAN_NOTICE("Left Mouse Button on mob/living = Smite the mob."))
	to_chat(user, SPAN_NOTICE("***********************************************************"))

/datum/buildmode_mode/smite/change_settings(mob/user)
	if(!length(GLOB.admin_smites))
		populate_admin_smites()

	var/list/smite_choices = list()
	for(var/datum/admin_smite/S in GLOB.admin_smites)
		smite_choices[S.display_name] = S

	var/punishment = tgui_input_list(user, "Choose a punishment", "DIVINE SMITING", smite_choices)
	if(isnull(punishment))
		return
	selected_smite = smite_choices[punishment]
	to_chat(user, SPAN_NOTICE("Selected smite: [selected_smite.display_name]"))

/datum/buildmode_mode/smite/handle_click(mob/user, params, object)
	var/list/pa = params2list(params)

	if(!pa.Find("left"))
		return

	if(!isliving(object))
		to_chat(user, SPAN_NOTICE("Target must be living."))
		return

	if(selected_smite == null)
		to_chat(user, SPAN_NOTICE("No smite selected."))
		return

	selected_smite.apply(object)
