/mob/living/silicon/pai/Life(seconds, times_fired)
	. = ..()
	if(QDELETED(src) || stat == DEAD)
		return
	if(silence_time)
		if(world.timeofday >= silence_time)
			silence_time = null
			to_chat(src, "<font color=green>Communication circuit reinitialized. Speech and messaging functionality restored.</font>")

	if(installed_software["doorjack"])
		var/datum/pai_software/door_jack/DJ = installed_software["doorjack"]
		if(DJ.cable)
			if(get_dist(src, DJ.cable) > 1)
				visible_message(SPAN_WARNING("The data cable connected to [src] rapidly retracts back into its spool!"))
				QDEL_NULL(DJ.cable)

/mob/living/silicon/pai/updatehealth(reason = "none given")
	if(status_flags & GODMODE)
		health = 100
		set_stat(CONSCIOUS)
	else
		health = 100 - getBruteLoss() - getFireLoss()
		update_stat("updatehealth([reason])")
		diag_hud_set_health()
		update_health_hud()

/mob/living/silicon/pai/update_health_hud()
	if(!healths)
		return

	var/severity = 0
	var/healthpercent = (health / maxHealth) * 100
	var/atom/movable/screen/healths/pai/HD = healths
	switch(healthpercent)
		if(100 to INFINITY)
			severity = 0
		if(81 to 99)
			severity = 1
		if(65 to 80)
			severity = 2
		if(49 to 64)
			severity = 3
		if(33 to 48)
			severity = 4
		if(17 to 32)
			severity = 5
		if(1 to 16)
			severity = 6
		else
			severity = 7

	HD.icon_state = "health[severity]"
