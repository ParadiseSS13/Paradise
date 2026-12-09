#define DEFAULT_PLAYER_OOC_COLOUR "#075FE5" // Can't initial() a global so we store the default in a macro instead
#define BUG_REPORT_CD (5 MINUTES)
GLOBAL_VAR_INIT(normal_ooc_colour, DEFAULT_PLAYER_OOC_COLOUR)

GLOBAL_VAR_INIT(member_ooc_colour, "#035417")
GLOBAL_VAR_INIT(mentor_ooc_colour, "#00B0EB")
GLOBAL_VAR_INIT(moderator_ooc_colour, "#184880")
GLOBAL_VAR_INIT(admin_ooc_colour, "#b82e00")

/client/verb/ooc(msg = "" as text)
	set name = "OOC"
	set category = "OOC"

	if(!mob)
		return
	if(IsGuestKey(key))
		to_chat(src, SPAN_DANGER("Guests may not use OOC.") , MESSAGE_TYPE_WARNING, confidential = TRUE)
		return

	if(!check_rights(R_ADMIN|R_MOD, 0))
		if(!GLOB.ooc_enabled)
			to_chat(src, SPAN_DANGER("OOC is globally muted.") , MESSAGE_TYPE_WARNING, confidential = TRUE)
			return
		if(!GLOB.dooc_enabled && (mob.stat == DEAD))
			to_chat(usr, SPAN_DANGER("OOC for dead mobs has been turned off.") , MESSAGE_TYPE_WARNING, confidential = TRUE)
			return
		if(check_mute(ckey, MUTE_OOC))
			to_chat(src, SPAN_DANGER("You cannot use OOC (muted).") , MESSAGE_TYPE_WARNING, confidential = TRUE)
			return

	if(!msg)
		msg = typing_input(src.mob, "", "ooc \"text\"")

	msg = trim(sanitize(copytext_char(msg, 1, MAX_MESSAGE_LEN)))
	if(!msg)
		return

	if(!(prefs.toggles & PREFTOGGLE_CHAT_OOC))
		to_chat(src, SPAN_DANGER("You have OOC muted.") )
		return

	if(!check_rights(R_ADMIN|R_MOD,0))
		if(!GLOB.ooc_enabled)
			to_chat(src, SPAN_DANGER("OOC is globally muted.") )
			return
		if(handle_spam_prevention(msg, MUTE_OOC, OOC_COOLDOWN))
			return
		if(findtext(msg, "byond://"))
			to_chat(src, "<B>Advertising other servers is not allowed.</B>")
			log_admin("[key_name(src)] has attempted to advertise in OOC: [msg]")
			message_admins("[key_name_admin(src)] has attempted to advertise in OOC: [msg]")
			return

	log_ooc(msg, src)
	mob.create_log(OOC_LOG, msg)

	var/display_colour = get_ooc_color()

	for(var/client/C in GLOB.clients)
		if(C.prefs.toggles & PREFTOGGLE_CHAT_OOC)
			var/display_name = key

			if(prefs.unlock_content)
				if(prefs.toggles & PREFTOGGLE_MEMBER_PUBLIC)
					var/icon/byond = icon('icons/member_content.dmi', "blag")
					display_name = "[bicon(byond)][display_name]"

			if(donator_level > 0)
				if(prefs.toggles & PREFTOGGLE_DONATOR_PUBLIC)
					var/icon/donator = icon('icons/ooc_tag_16x.png')
					display_name = "[bicon(donator)][display_name]"

			if(holder)
				if(holder.fakekey)
					if(C.holder && C.holder.rights & R_ADMIN)
						display_name = "[holder.fakekey]/([key])"
					else
						display_name = holder.fakekey

			if(GLOB.configuration.general.enable_ooc_emoji)
				msg = emoji_parse(msg)

			to_chat(C, "<font color='[display_colour]'>[SPAN_OOC("[SPAN_PREFIX("OOC:")] <EM>[display_name]:</EM> [SPAN_MESSAGE("[msg]")]")]</font>")

/client/proc/get_ooc_color()
	if(!holder || holder.fakekey)
		if(prefs.unlock_content && (prefs.toggles & PREFTOGGLE_MEMBER_PUBLIC))
			return GLOB.member_ooc_colour
		return GLOB.normal_ooc_colour
	if(!check_rights(R_ADMIN, FALSE))
		if(check_rights(R_MOD, FALSE))
			return GLOB.moderator_ooc_colour
		return GLOB.mentor_ooc_colour
	if(!GLOB.configuration.admin.allow_admin_ooc_colour)
		return GLOB.admin_ooc_colour
	return prefs.ooccolor

/proc/toggle_ooc()
	GLOB.ooc_enabled = (!GLOB.ooc_enabled)
	if(GLOB.ooc_enabled)
		to_chat(world, "<B>The OOC channel has been globally enabled!</B>")
	else
		to_chat(world, "<B>The OOC channel has been globally disabled!</B>")

/proc/auto_toggle_ooc(on)
	if(GLOB.configuration.general.auto_disable_ooc && GLOB.ooc_enabled != on)
		toggle_ooc()

/client/verb/looc(msg = "" as text)
	set name = "LOOC"
	set desc = "Local OOC, seen only by those in view."
	set category = "OOC"

	if(!mob)
		return
	if(IsGuestKey(key))
		to_chat(src, SPAN_DANGER("Guests may not use LOOC.") , MESSAGE_TYPE_WARNING, confidential = TRUE)
		return

	if(!check_rights(R_ADMIN|R_MOD,0))
		if(!GLOB.looc_enabled)
			to_chat(src, SPAN_DANGER("LOOC is globally muted.") , MESSAGE_TYPE_WARNING, confidential = TRUE)
			return
		if(!GLOB.dooc_enabled && (mob.stat == DEAD))
			to_chat(usr, SPAN_DANGER("LOOC for dead mobs has been turned off.") , MESSAGE_TYPE_WARNING, confidential = TRUE)
			return
		if(check_mute(ckey, MUTE_OOC))
			to_chat(src, SPAN_DANGER("You cannot use LOOC (muted).") , MESSAGE_TYPE_WARNING, confidential = TRUE)
			return

	if(!msg)
		msg = typing_input(src.mob, "Local OOC, seen only by those in view.", "looc \"text\"")

	msg = trim(sanitize(copytext_char(msg, 1, MAX_MESSAGE_LEN)))
	if(!msg)
		return

	if(!(prefs.toggles & PREFTOGGLE_CHAT_LOOC))
		to_chat(src, SPAN_DANGER("You have LOOC muted.") )
		return

	if(!check_rights(R_ADMIN|R_MOD,0))
		if(handle_spam_prevention(msg, MUTE_OOC, OOC_COOLDOWN))
			return
		if(findtext(msg, "byond://"))
			to_chat(src, "<B>Advertising other servers is not allowed.</B>")
			log_admin("[key_name(src)] has attempted to advertise in LOOC: [msg]")
			message_admins("[key_name_admin(src)] has attempted to advertise in LOOC: [msg]")
			return

	log_looc(msg, src)
	mob.create_log(LOOC_LOG, msg)
	if(isliving(mob))
		for(var/mob/M in viewers(7, mob))
			if(M.client?.prefs.toggles2 & PREFTOGGLE_2_RUNECHAT)
				M.create_chat_message(mob, msg, FALSE, symbol = RUNECHAT_SYMBOL_LOOC)
	var/mob/source = mob.get_looc_source()
	var/list/heard = get_mobs_in_view(7, source)

	var/display_name = key
	if(holder && holder.fakekey)
		display_name = holder.fakekey
	if(mob.stat != DEAD)
		display_name = mob.name

	for(var/client/target in GLOB.clients)
		if(target.prefs.toggles & PREFTOGGLE_CHAT_LOOC)
			var/prefix = ""
			var/admin_stuff = ""
			var/send = 0

			if(target in GLOB.admins)
				if(check_rights(R_ADMIN|R_MOD,0,target.mob))
					admin_stuff += "/([key])"
					if(target != src)
						admin_stuff += " ([admin_jump_link(mob)])"

			if(target.mob in heard)
				send = 1
				if(is_ai(target.mob))
					prefix = " (Core)"

			else if(is_ai(target.mob)) // Special case
				var/mob/living/silicon/ai/A = target.mob
				if(A.eyeobj in hearers(7, source))
					send = 1
					prefix = " (Eye)"

			if(!send && (target in GLOB.admins))
				if(check_rights(R_ADMIN|R_MOD,0,target.mob))
					send = 1
					prefix = "(R)"

			if(send)
				to_chat(target, SPAN_OOC("[SPAN_LOOC("LOOC[SPAN_PREFIX("[prefix]: ")]<em>[display_name][admin_stuff]:</em> [SPAN_MESSAGE("[msg]")]")]"), MESSAGE_TYPE_OOC)


/client/verb/fit_viewport()
	set name = "Fit Viewport"
	set desc = "Fit the map and leave room for chat."
	set category = "Special Verbs"

	fit_map_pane()

/client/proc/fit_map_pane(automatic = FALSE)
	var/list/map = params2list(winget(src, "paramapwindow.map", "size;view-size;zoom;icon-size"))
	var/list/pane = splittext(map["size"], "x")
	var/list/drawn = splittext(map["view-size"], "x")
	if(length(pane) != 2 || length(drawn) != 2)
		return
	var/width = text2num(pane[1])
	var/height = text2num(pane[2])
	var/drawn_width = text2num(drawn[1])
	var/drawn_height = text2num(drawn[2])
	if(!width || !height || !drawn_width || !drawn_height)
		return

	var/list/split = params2list(winget(src, "mainwindow.mainvsplit", "size;splitter"))
	var/list/split_size = splittext(split["size"], "x")
	if(length(split_size) != 2)
		return
	var/split_width = text2num(split_size[1])
	var/divider = text2num(split["splitter"])
	if(!split_width || isnull(divider) || (automatic && isnull(manual_map_split)))
		return
	var/desired = drawn_width
	if(!text2num(map["zoom"]) && !text2num(map["icon-size"]))
		desired = round(height * drawn_width / drawn_height)
	desired = min(desired, split_width - min(240, round(split_width / 4)))
	if(abs(desired - width) > 1)
		var/position = clamp(divider + 100 * (desired - width) / split_width, 0, 100)
		winset(src, "mainwindow.mainvsplit", "splitter=[position]")

/client/proc/load_viewport_layout()
	// Wait for their skin to finish loading first, winget just gets blank text before then
	for(var/i in 1 to 60)
		if(winexists(src, "mainwindow.manual_map_split"))
			break
		sleep(1 SECONDS)
	var/saved = winget(src, "mainwindow.manual_map_split", "text")
	manual_map_split = length(saved) ? text2num(saved) : null
	winset(src, "menu.auto_fit", "is-checked=[!isnull(manual_map_split)]")
	// If they quit while ghost zoomed, put their old icon size back
	var/zoom_icon_size = winget(src, "mainwindow.zoom_icon_size", "text")
	if(length(zoom_icon_size))
		winset(src, "mainwindow.zoom_icon_size", "text=")
		set_map_icon_size(text2num(zoom_icon_size))
	var/icon_size = winget(src, "paramapwindow.map", "icon-size")
	if(length(icon_size))
		ViewPreferedIconSize = text2num(icon_size)
	queue_viewport_fit()

/client/verb/toggle_auto_fit()
	set name = "Toggle Auto Fit"
	set hidden = TRUE

	if(isnull(manual_map_split))
		var/position = text2num(winget(src, "mainwindow.mainvsplit", "splitter"))
		if(isnull(position))
			return
		manual_map_split = position
		queue_viewport_fit()
	else
		winset(src, "mainwindow.mainvsplit", "splitter=[manual_map_split]")
		manual_map_split = null
	winset(src, "mainwindow.manual_map_split", "text=[manual_map_split]")
	winset(src, "menu.auto_fit", "is-checked=[!isnull(manual_map_split)]")

/client/verb/viewport_resized()
	set hidden = TRUE

	queue_viewport_fit()

/client/proc/queue_viewport_fit(forced = FALSE)
	if(forced || !isnull(manual_map_split))
		addtimer(CALLBACK(src, PROC_REF(fit_map_pane), !forced), 0.5 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)

/client/verb/set_map_icon_size(size as num)
	set hidden = TRUE

	// The pixel sizes in the Icons menu of skin.dmf. 0 is "Stretch to fit"
	if(size in list(0, 32, 48, 64, 80, 96, 112, 128))
		ViewPreferedIconSize = size
		winset(src, "paramapwindow.map", "icon-size=[size]")
		queue_viewport_fit()


/mob/proc/get_looc_source()
	return src

/mob/living/silicon/ai/get_looc_source()
	if(eyeobj)
		return eyeobj
	return src

/client/verb/fix_stat_panel()
	set name = "Fix Stat Panel"
	set hidden = TRUE

	init_verbs()

/client/verb/show_own_notes()
	set name = "Show My Notes"
	set desc = "View your public notes."
	set category = "OOC"

	if(!key)
		return
	if(!SSdbcore.IsConnected())
		to_chat(src, SPAN_DANGER("Failed to establish database connection.") )
		return
	var/list/output = list("<!DOCTYPE html>")
	var/datum/db_query/query_get_notes = SSdbcore.NewQuery({"
		SELECT timestamp, notetext, adminckey, last_editor, server, crew_playtime, round_id
		FROM notes WHERE ckey=:targetkey AND deleted=0 AND public=1 ORDER BY timestamp"}, list(
			"targetkey" = ckey
		))
	if(!query_get_notes.warn_execute())
		to_chat(src, SPAN_DANGER("Unfortunately, we were not able to retrieve your notes.") )
		qdel(query_get_notes)
		return
	output += "<h2><center>Notes of [ckey]</center></h2><br><center><font size='1'>Don't discuss warnings or other punishments from the admins in Paradise Discord.</font></center>"
	output += "<hr style='background:#000000; border:0; height:3px'>"
	var/found_notes = FALSE
	while(query_get_notes.NextRow())
		found_notes = TRUE
		var/timestamp = query_get_notes.item[1]
		var/notetext = query_get_notes.item[2]
		var/adminckey = query_get_notes.item[3]
		var/last_editor = query_get_notes.item[4]
		var/server = query_get_notes.item[5]
		var/mins = text2num(query_get_notes.item[6])
		var/round_id = text2num(query_get_notes.item[7])
		output += "<b>[timestamp][round_id ? " (Round [round_id])" : ""] | [server] | [adminckey]"
		if(mins)
			var/playstring = get_exp_format(mins)
			output += " | [playstring] as Crew"
		output += "</b>"

		if(last_editor)
			output += " <font size='1'>Last edit by [last_editor].</font>"
		output += "<br>[replacetext(notetext, "\n", "<br>")]<hr style='background:#000000; border:0; height:1px'>"
	if(!found_notes)
		output += "<b>You have no public notes.</b>"
	qdel(query_get_notes)
	var/datum/browser/popup = new(mob, "show_public_notes", "Public Notes", 900, 500)
	popup.set_content(output.Join(""))
	popup.open()

/client/verb/submitbug()
	set name = "Report a Bug"
	set desc = "Submit a bug report."
	set category = "OOC"
	set hidden = TRUE
	if(!usr?.client)
		return

	if(GLOB.bug_report_time[usr.ckey] && world.time < (GLOB.bug_report_time[usr.client] + BUG_REPORT_CD))
		var/cd_total_time = GLOB.bug_report_time[usr.ckey] + BUG_REPORT_CD - world.time
		var/cd_minutes = round(cd_total_time / (1 MINUTES))
		var/cd_seconds = round((cd_total_time - cd_minutes MINUTES) / (1 SECONDS))
		tgui_alert(usr, "You must wait another [cd_minutes]:[cd_seconds < 10 ? "0" : ""][cd_seconds] minute[cd_minutes < 2 ? "" : "s"] before submitting another bug report", "Bug Report Rate Limit")
		return

	var/datum/tgui_bug_report_form/report = new(usr)

	report.ui_interact(usr)
	return

#undef DEFAULT_PLAYER_OOC_COLOUR
#undef BUG_REPORT_CD
