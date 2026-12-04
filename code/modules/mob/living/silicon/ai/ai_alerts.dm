/datum/ui_module/silicon_alerts
	name = "Current station alerts"

/datum/ui_module/silicon_alerts/ui_state(mob/user)

/datum/ui_module/silicon_alerts/ui_data(mob/user)

/datum/ui_module/silicon_alerts/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SiliconAlerts", name)
		ui.open()

/datum/ui_module/silicon_alerts/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()

