/mob/camera/flock/overmind
	name = "Flockmind"
	desc = "A ghostly conglomerate of signals and sentient radio waves."

	see_invisible = SEE_INVISIBLE_FLOCK

	actions_to_grant = list(
		/datum/action/cooldown/flock/create_rift,
	)

	/// Granted after create_rift is cast.
	var/list/grant_upon_start = list(
		/datum/action/cooldown/flock/control_panel,
		/datum/action/cooldown/flock/create_structure,
		/datum/action/cooldown/flock/partition_mind,
		/datum/action/cooldown/flock/diffract_drone,
		/datum/action/cooldown/flock/control_drone,
		/datum/action/cooldown/flock/designate_tile,
		/datum/action/cooldown/flock/designate_deconstruct,
		/datum/action/cooldown/flock/designate_enemy,
		/datum/action/cooldown/flock/designate_ignore,
		/datum/action/cooldown/flock/ping,
		/datum/action/cooldown/flock/repair_burst,
		/datum/action/cooldown/flock/radio_blast,
		/datum/action/cooldown/flock/radio_talk,
		/datum/action/cooldown/flock/gatecrash,
	)

/mob/camera/flock/overmind/Initialize(mapload, join_flock)
	. = ..()
	flock.register_overmind(src)
	real_name = "Flockmind [flock.name]"

/mob/camera/flock/overmind/Destroy()
	flock?.overmind = null // This shouldnt really happen
	return ..()

/mob/camera/flock/overmind/Login()
	. = ..()
	flock.refresh_unlockables()

/mob/camera/flock/overmind/Logout()
	. = ..()
	// If we disconnect, free our homeboy
	var/datum/action/cooldown/flock/control_drone/control_drone = locate() in actions
	control_drone?.free_drone()

/mob/camera/flock/overmind/examine(mob/user)
	if(!isflockmob(user))
		return ..()

	. = list(
		SPAN_FLOCKSAY("<b>###=- Ident confirmed, data packet received.</b>"),
		SPAN_FLOCKSAY("<b>ID:</b> [real_name]"),
		SPAN_FLOCKSAY("<b>Flock:</b> [flock.name || "N/A"]"),
		SPAN_FLOCKSAY("<b>Bandwidth:</b> [flock.bandwidth.has_points()]"),
		SPAN_FLOCKSAY("<b>Substrate:</b> [flock.get_total_substrate()]"),
		SPAN_FLOCKSAY("<b>System Integrity: [flock.get_total_health_percentage()]%</b>"),
		SPAN_FLOCKSAY("<b>Cognition:</b> COMPUTATIONAL NEXUS"),
		SPAN_FLOCKSAY("<b>###=-</b>"),
	)

/mob/camera/flock/overmind/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data
	status_tab_data[++status_tab_data.len] = list("", "")
	status_tab_data[++status_tab_data.len] = list("Total Bandwidth: ", "[flock.bandwidth.has_points()]")
	status_tab_data[++status_tab_data.len] = list("Used Bandwidth: ", "[flock.used_bandwidth]")
	status_tab_data[++status_tab_data.len] = list("Available Bandwidth: ", "[flock.available_bandwidth()]")

/mob/camera/flock/overmind/so_very_sad_death()
	var/datum/flock/old_flock = flock
	flock = null
	old_flock?.overmind = null // to prevent infinite loop
	old_flock.game_over()
	for(var/mob/M as anything in GLOB.player_list)
		if(!M.mind)
			continue
		if(isflockmob(M) || isobserver(M) || issilicon(M))
			M.playsound_local(M, 'sound/goonstation/flockmind/flockmind_deathcry.ogg', 30, FALSE)
			continue
		if(!ishuman(M))
			continue
		var/mob/living/carbon/human/guy = M
		var/obj/item/radio/worn_radio
		for(var/obj/item/I in guy.get_contents())
			if(istype(I, /obj/item/radio))
				worn_radio = I
				break
		if(istype(worn_radio) && guy.can_hear() && worn_radio.listening)
			guy.playsound_local(guy, 'sound/goonstation/flockmind/flockmind_deathcry.ogg', 30, FALSE)
	. = ..()

/mob/camera/flock/overmind/proc/spawn_rift(turf/T)
	new /obj/structure/flock/rift(T, flock)

	var/datum/action/cooldown/flock/create_rift/rift_action = locate() in actions
	rift_action.Remove(src)

	for(var/datum/action/A as anything in grant_upon_start)
		A = new A()
		A.Grant(src)

	flock.start()

	addtimer(CALLBACK(GLOB.major_announcement, /datum/announcer/proc/Announce, "Unknown radio-synthetic entities have manifested on [station_name()]. All personnel must contain the outbreak.", "Flockmind Rift Detected", 'sound/effects/siren-spooky.ogg', FALSE, null, 'sound/AI/outbreak_flockmind.ogg'), 4000)
