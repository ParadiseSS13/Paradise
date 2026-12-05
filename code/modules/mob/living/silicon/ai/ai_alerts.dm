/datum/ui_module/silicon_alerts
	name = "Current station alerts"

/datum/ui_module/silicon_alerts/ui_state(mob/user)
	/*
	var/z = 2
	var/list/dat = list("<!DOCTYPE html><meta charset='utf-8'><head><title>Current Station Alerts</title><meta http-equiv='Refresh' content='10'></head><body>\n")
	dat += "<a href='byond://?src=[UID()];mach_close=aialerts'>Close</a><br><br>"
	var/list/list/temp_alarm_list = GLOB.alarm_manager.alarms.Copy()
	for(var/cat in temp_alarm_list)
		if(!(cat in user.alarms_listened_for))
			continue
		var/list/list/L = temp_alarm_list[cat].Copy()
		for(var/alarm in L)
			var/list/list/alm = L[alarm].Copy()
			var/area_name = alm[1]
			var/C = alm[2]
			var/list/list/sources = alm[3].Copy()
			for(var/thing in sources)
				var/atom/A = locateUID(thing)
				if(A && A.z != z)
					L -= alarm
					continue
				dat += "<nobr>"
				if(C && islist(C))
					var/dat2 = ""
					for(var/cam in C)
						var/obj/machinery/camera/I = locateUID(cam)
						if(!QDELETED(I))
							dat2 += "[(dat2 == "") ? "" : " | "]<a href=byond://?src=[UID()];switchcamera=[cam]>[I.c_tag]</A>"
					dat += "-- [area_name] ([(dat2 != "") ? dat2 : "No Camera"])"
				else
					dat += "-- [area_name] (No Camera)"
				if(length(sources) > 1)
					dat += "- [length(sources)] sources"
				dat += "</nobr><br>\n"
		if(!length(L))
			dat += "-- All Systems Nominal<br>\n"
		dat += "<br>\n"
		*/

/datum/ui_module/silicon_alerts/ui_data(mob/user)
	var/list/data = list()
	if(!istype(user, /mob/living/silicon))
		return
	var/mob/living/silicon/U = user
	var/list/list/temp_alarm_list = GLOB.alarm_manager.alarms.Copy()
	for(var/cat in temp_alarm_list)
		if(!(cat in U.alarms_listened_for))
			continue
		var/list/list/L = temp_alarm_list[cat]
		for(var/alarm in L)
			var/list/list/alm = L[alarm]
			var/area_name = alm[1]
			var/C = alm[2]
			var/camera
			for(var/cam in C)
				var/obj/machinery/camera/I = locateUID(cam)
				if(QDELETED(I))
					continue
				if(!I.status)
					continue
				camera = cam
				break // We found the one camera we need so we don't need to loop over the other ones.
			var/list/alarm_data = list(
				"areaName" = area_name,
				"cameraUid" = camera,
				"category" = cat
			)
			data["alerts"] += list(alarm_data)
	data["isRobot"] = istype(user, /mob/living/silicon/robot)
	return data

/datum/ui_module/silicon_alerts/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SiliconAlerts", name)
		ui.open()

/datum/ui_module/silicon_alerts/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
