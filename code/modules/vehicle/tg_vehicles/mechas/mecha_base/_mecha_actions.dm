/datum/action/vehicle/sealed/mecha
	var/obj/tgvehicle/sealed/mecha/chassis = null
	button_icon = 'icons/mob/actions/actions_mecha.dmi' // Resprite these button icons.

/datum/action/vehicle/sealed/mecha/eject
	name = "Eject"
	desc = "Leave the loving embrace of your mech, watch your step!"
	button_icon_state = "mech_eject"

/datum/action/vehicle/sealed/mecha/eject/Trigger(left_click)
	if(..() && istype(chassis))
		chassis.mob_try_exit(owner, owner)

/datum/action/vehicle/sealed/mecha/internals
	name = "Toggle Internal Airtank"
	desc = "Switch the cabin between a closed and open air system."
	button_icon_state = "mech_internals_off"

/datum/action/vehicle/sealed/mecha/internals/Trigger(left_click)
	if(..() && istype(chassis))
		chassis.use_internal_tank = !chassis.use_internal_tank
		button_icon_state = "mech_internals_[chassis.use_internal_tank ? "on" : "off"]"
		chassis.pilot_message("Now taking air from [chassis.use_internal_tank ? "internal airtank" : "environment"].")
		chassis.log_message("Now taking air from [chassis.use_internal_tank ? "internal airtank" : "environment"].")
		build_all_button_icons()

/datum/action/vehicle/sealed/mecha/headlights
	name = "Toggle Lights"
	desc = "High-power lights mounted on the mech."
	button_icon_state = "mech_lights_off"

/datum/action/vehicle/sealed/mecha/headlights/Trigger(left_click)
	chassis.headlights_toggle = !chassis.headlights_toggle
	to_chat(owner, SPAN_NOTICE("You turn [chassis.headlights_toggle ? "on" : "off"] [src]'s lights"))
	if(chassis.headlights_toggle)
		chassis.set_light(chassis.headlight_range, chassis.headlight_power)
	else
		chassis.remove_light()
	button_icon_state = "mech_lights_[chassis.headlights_toggle ? "on" : "off"]"
	build_all_button_icons()
	playsound(owner, chassis.headlights_toggle ? 'sound/weapons/gun_interactions/pistol_magin.ogg' : 'sound/weapons/gun_interactions/pistol_magout.ogg', 40, TRUE)


/datum/action/vehicle/sealed/mecha/diagnostics // MIXTODO - TGUI Mech panel
	name = "Open Diagnostics Computer"
	desc = "Bring up a detailed control and diagnostics panel for your mech."
	button_icon_state = "mech_view_stats"
