/obj/tgvehicle/sealed/mecha/proc/log_message(message, critical = FALSE)
	var/list/new_log = list()
	var/curr_time = station_time()
	if(!curr_time) // we need a time regardless
		curr_time = "00:00:00"
	new_log["time"] = curr_time
	new_log["msg"] = message
	new_log["crit"] = critical
	log += new_log

/obj/tgvehicle/sealed/mecha/proc/log_append_last(message)
	if(!length(log))
		log_message(message)
		return
	var/list/to_append = log[(length(log))]
	if(!islist(to_append))
		return
	to_append["msg"] += " [message]"

/// Clears all logs, provided message will generate a new log with it, or no log if not provided
/obj/tgvehicle/sealed/mecha/proc/log_clear(message)
	log.len = 0
	if(message)
		log_message(message)

/obj/tgvehicle/sealed/mecha/proc/pilot_message(message)
	if(!message || !driver_amount())
		return
	var/list/temp_drivers = return_drivers()
	for(var/mob/living/pilot in temp_drivers)
		to_chat(pilot, message)

/obj/tgvehicle/sealed/mecha/proc/pilot_sound(sound_to_send, sound_volume = 100)
	if(!sound_to_send || !driver_amount())
		return
	var/list/temp_drivers = return_drivers()
	for(var/mob/living/pilot in temp_drivers)
		SEND_SOUND(pilot, sound(sound_to_send, volume = sound_volume))
