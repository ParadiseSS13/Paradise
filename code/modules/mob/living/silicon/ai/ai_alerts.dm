/datum/ui_module/silicon_alerts
	name = "Current station alerts"

/datum/ui_module/silicon_alerts/ui_state(mob/user)
	return GLOB.default_state

/datum/ui_module/silicon_alerts/ui_data(mob/user)
	var/list/data = list()
	if(!istype(user, /mob/living/silicon))
		return
	var/mob/living/silicon/U = user
	var/list/categories = list()
	var/list/list/temp_alarm_list = GLOB.alarm_manager.alarms.Copy()
	for(var/cat in temp_alarm_list)
		if(!(cat in U.alarms_listened_for))
			continue
		categories += cat
		var/list/list/L = temp_alarm_list[cat]
		for(var/alarm in L)
			var/list/list/alm = L[alarm]
			var/area_name = alm[1]
			var/C = alm[2]
			if(!C) // Some areas may not have a camera, in this case we just send the area name and category, frontend handles the rest.
				var/list/alarm_data = list(
					"areaName" = area_name,
					"cameraName" = null, // This is handeled on the frontend.
					"cameraUID" = null, // This too.
					"category" = cat
				)
				data["alerts"] += list(alarm_data)
			else
				for(var/cam in C)
					var/obj/machinery/camera/I = locateUID(cam)
					if(QDELETED(I))
						continue
					if(!I.status)
						continue
					var/list/alarm_data = list(
						"areaName" = area_name,
						"cameraName" = I.c_tag,
						"cameraUID" = cam,
						"category" = cat
					)
					data["alerts"] += list(alarm_data)
					break // We found the one camera we need so we don't need to loop over the other ones.

	data["categories"] = categories
	data["isRobot"] = istype(user, /mob/living/silicon/robot)
	return data

/datum/ui_module/silicon_alerts/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SiliconAlerts", name)
		ui.open()

/datum/ui_module/silicon_alerts/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(!issilicon(ui.user))
		return
	var/mob/living/silicon/ai/AI = null
	if(is_ai(ui.user))
		AI = ui.user

	switch(action)
		if("camera")
			var/obj/machinery/camera/camera = locateUID(params["cameraUID"])
			if(!istype(camera, /obj/machinery/camera))
				to_chat(AI, SPAN_ALERT("uh oh something went wrong please Ahelp or file a bug report, camera action."))
				return
			AI.switchCamera(camera)

