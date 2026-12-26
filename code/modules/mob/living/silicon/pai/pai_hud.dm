/atom/movable/screen/pai
	icon = 'icons/mob/screen_robot.dmi'

/atom/movable/screen/pai/Click()
	. = ..()
	if(isobserver(usr))
		return TRUE

/atom/movable/screen/pai/language_menu
	name = "language menu"
	icon_state = "talk_wheel"
	screen_loc = UI_BORG_LANUGAGE_MENU

/atom/movable/screen/pai/language_menu/Click()
	var/mob/M = usr
	if(!istype(M))
		return
	M.check_languages()

/atom/movable/screen/pai/radio
	name = "radio"
	icon_state = "radio"

/atom/movable/screen/pai/radio/Click()
	if(..())
		return
	if(ispAI(usr))
		var/mob/living/silicon/pai/R = usr
		R.radio_menu()

/atom/movable/screen/pai/lamp
	name = "Toggle Flashlight"
	icon_state = "lamp0"
	screen_loc = UI_BORG_LAMP

/atom/movable/screen/pai/lamp/Click()
	if(..())
		return
	if(ispAI(usr))
		var/mob/living/silicon/pai/R = usr
		if(R.control_headlamp())
			icon_state = "lamp2"
		else
			icon_state = "lamp0"

/atom/movable/screen/pai/pda
	name = "internal PDA"
	icon_state = "pda"
	screen_loc = UI_BORG_PDA

/atom/movable/screen/pai/pda/Click()
	if(..())
		return
	var/mob/living/silicon/pai/P = usr
	P.open_pda()

/atom/movable/screen/pai/sensors
	name = "Toggle Sensor Augmentation"
	icon_state = "sensor"
	screen_loc = UI_BORG_SENSOR

/atom/movable/screen/pai/sensors/Click()
	if(..())
		return
	if(ispAI(usr))
		var/mob/living/silicon/pai/P = usr
		P.sensor_mode()

/atom/movable/screen/pai/mov_intent
	name = "fast/slow toggle"
	icon_state = "running"

/atom/movable/screen/pai/mov_intent/Click()
	if(..())
		return
	usr.toggle_move_intent()

/datum/hud/pai
	var/atom/movable/screen/pai_modules_background


/datum/hud/pai/New(mob/user)
	..()

	pai_modules_background = new()
	pai_modules_background.icon_state = "block"
	pai_modules_background.layer = HUD_LAYER // Objects that appear on screen are on layer 20, UI should be just below it.
	pai_modules_background.plane = HUD_PLANE

	var/atom/movable/screen/using
	var/mob/living/silicon/pai/mymobR = mymob

//Language menu
	using = new /atom/movable/screen/pai/language_menu()
	using.screen_loc = UI_BORG_LANUGAGE_MENU
	static_inventory += using

//Radio
	using = new /atom/movable/screen/pai/radio()
	using.screen_loc = UI_BORG_RADIO
	static_inventory += using

//Sec/Med HUDs
	using = new /atom/movable/screen/pai/sensors()
	using.screen_loc = UI_BORG_SENSOR
	static_inventory += using

//Intent
// Attack intent
	using = new /atom/movable/screen/act_intent/pai()
	using.icon_state = mymob.a_intent
	static_inventory += using
	action_intent = using

// Movement intent
	using = new /atom/movable/screen/pai/mov_intent()
	using.icon_state = (mymob.m_intent == MOVE_INTENT_RUN ? "running" : "walking")
	static_inventory += using
	using.screen_loc = UI_MOVI
	move_intent = using

//Health
	mymob.healths = new /atom/movable/screen/healths/pai()
	infodisplay += mymob.healths
	mymob.staminas = new /atom/movable/screen/healths/stamina()
	infodisplay += mymob.staminas

	mymob.pullin = new /atom/movable/screen/pull()
	mymob.pullin.icon = 'icons/mob/screen_robot.dmi'
	mymob.pullin.hud = src
	mymob.pullin.update_icon(UPDATE_ICON_STATE)
	mymob.pullin.screen_loc = UI_BORG_PULL
	hotkeybuttons += mymob.pullin

	zone_select = new /atom/movable/screen/zone_sel/pai()
	zone_select.hud = src
	zone_select.update_icon(UPDATE_OVERLAYS)
	static_inventory += zone_select

//Headlamp
	mymobR.lamp_button = new /atom/movable/screen/pai/lamp()
	mymobR.lamp_button.screen_loc = UI_BORG_LAMP
	static_inventory += mymobR.lamp_button

// PDA
	using = new /atom/movable/screen/pai/pda()
	static_inventory += using
	mymobR.pda_button = using
	using.screen_loc = UI_BORG_THRUSTERS

/datum/hud/pai/Destroy()
	var/mob/living/silicon/pai/myrob = mymob
	myrob.lamp_button = null
	myrob.thruster_button = null

	return ..()
