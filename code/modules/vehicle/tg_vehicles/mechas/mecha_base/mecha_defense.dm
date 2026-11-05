#define OCCUPANT_LOGGING pilot ? pilot : "empty mech"

/obj/tgvehicle/sealed/mecha/proc/get_armour_facing(relative_dir)
	switch(abs(relative_dir))
		if(180) // BACKSTAB!
			return facing_modifiers[MECHA_BACK_ARMOUR]
		if(0, 45)
			return facing_modifiers[MECHA_FRONT_ARMOUR]
	return facing_modifiers[MECHA_SIDE_ARMOUR] //always return non-0

/obj/tgvehicle/sealed/mecha/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir)
/*	for(var/obj/item/mecha_parts/mecha_equipment/pulse_shield/shield in equipment) MIXTODO - Move shield code to the shield itself.
		if(selected == shield && !leg_overload_mode && !istype(cell, /obj/item/stock_parts/cell/infinite) && pilot)
			var/required_power = shield.energy_drain * damage_amount
			if(cell && cell.use(required_power))
				log_message("Took [damage_amount] points of damage. Damage absorbed by [shield].")
				damage_amount = 0
				spark_system.start()
			else
				occupant_message(SPAN_USERDANGER("Shield breached!"))
				shield.on_unequip() */
	. = ..()
	if(. && obj_integrity > 0)
		spark_system.start()
		switch(damage_flag)
			if(FIRE)
				try_internal_damage(list(MECHA_INT_FIRE,MECHA_INT_TEMP_CONTROL))
			if(MELEE)
				try_internal_damage(list(MECHA_INT_TEMP_CONTROL,MECHA_INT_TANK_BREACH,MECHA_INT_CONTROL_LOST))
			else
				try_internal_damage(list(MECHA_INT_FIRE,MECHA_INT_TEMP_CONTROL,MECHA_INT_TANK_BREACH,MECHA_INT_CONTROL_LOST,MECHA_INT_SHORT_CIRCUIT))
//		if((. >= 5 || prob(33)) && !(. == 1 && leg_overload_mode)) //If it takes 1 damage and leg_overload_mode is true, do not say TAKING DAMAGE! to the user several times a second.
//			occupant_message(SPAN_USERDANGER("Taking damage!")) MIXTODO - Fix this
		log_message("Hull Damage: [.] | [damage_type]. | [dir2text(attack_dir)]", TRUE)

/obj/tgvehicle/sealed/mecha/run_obj_armor(damage_amount, damage_type, damage_flag = 0, attack_dir)
	. = ..()
	if(!damage_amount)
		return FALSE
	var/booster_deflection_modifier = 1
	var/booster_damage_modifier = 1
	if(damage_flag == BULLET || damage_flag == LASER || damage_flag == ENERGY)
		for(var/obj/item/mecha_parts/mecha_equipment/antiproj_armor_booster/B in equipment)
			if(B.projectile_react())
				booster_deflection_modifier = B.deflect_coeff
				booster_damage_modifier = B.damage_coeff
				break
	else if(damage_flag == MELEE)
		for(var/obj/item/mecha_parts/mecha_equipment/anticcw_armor_booster/B in equipment)
			if(B.attack_react())
				booster_deflection_modifier *= B.deflect_coeff
				booster_damage_modifier *= B.damage_coeff
				break

	if(attack_dir)
		var/facing_modifier = get_armour_facing(dir2angle(attack_dir) - dir2angle(dir))
		log_debug(facing_modifier)
		booster_damage_modifier /= facing_modifier
		booster_deflection_modifier *= facing_modifier
	if(prob(deflect_chance * booster_deflection_modifier))
		visible_message(SPAN_DANGER("[src]'s armour deflects the attack!"))
		log_message("Armor deflected [damage_amount] damage.", TRUE)
		return FALSE
	if(.)
		. *= booster_damage_modifier

/obj/tgvehicle/sealed/mecha/attack_hand(mob/living/user)
	user.changeNext_move(CLICK_CD_MELEE)
	user.do_attack_animation(src, ATTACK_EFFECT_PUNCH)
	playsound(loc, 'sound/weapons/tap.ogg', 40, TRUE, -1)
	user.visible_message(
		SPAN_NOTICE("[user] hits [name]. Nothing happens"),
		SPAN_NOTICE("You hit [name] with no visible effect.")
	)

/obj/tgvehicle/sealed/mecha/attack_alien(mob/living/user)
	log_message("Attacked by alien lifeform ([user]).")
	add_attack_logs(user, OCCUPANT_LOGGING, "Alien attacked mech [src]")
	playsound(src.loc, 'sound/weapons/slash.ogg', 100, TRUE)
	attack_generic(user, 15, BRUTE, MELEE, 0)

/obj/tgvehicle/sealed/mecha/attack_animal(mob/living/simple_animal/user)
	log_message("Attacked by lifeform ([user])")
	if(!user.melee_damage_upper && !user.obj_damage)
		user.custom_emote(EMOTE_VISIBLE, "[user.friendly] [src].")
		return FALSE
	else
		var/play_soundeffect = TRUE
		var/animal_damage = rand(user.melee_damage_lower,user.melee_damage_upper)
		if(user.obj_damage)
			animal_damage = min(animal_damage * 2, user.obj_damage * 2)
		animal_damage = max(animal_damage, min(10 * user.environment_smash, 40))
		if(animal_damage)
			add_attack_logs(user, OCCUPANT_LOGGING, "Animal attacked mech [src]")
		if(user.environment_smash)
			play_soundeffect = FALSE
			playsound(src, 'sound/effects/bang.ogg', 50, TRUE)
		attack_generic(user, animal_damage, user.melee_damage_type, MELEE, play_soundeffect)
		return TRUE

/obj/tgvehicle/sealed/mecha/handle_basic_attack(mob/living/basic/attacker, list/modifiers)
	log_message("Attacked by lifeform ([attacker])")
	if(!attacker.melee_damage_upper && !attacker.obj_damage)
		attacker.custom_emote(EMOTE_VISIBLE, "[attacker.friendly_verb_continuous] [src].")
		return FALSE
	var/play_soundeffect = TRUE
	var/animal_damage = rand(attacker.melee_damage_lower, attacker.melee_damage_upper)
	if(attacker.obj_damage)
		animal_damage = min(animal_damage * 2, attacker.obj_damage * 2)
	animal_damage = max(animal_damage, min(10 * attacker.environment_smash, 40))
	if(animal_damage)
		add_attack_logs(attacker, OCCUPANT_LOGGING, "Basic mob attacked mech [src]")
	if(attacker.environment_smash)
		play_soundeffect = FALSE
		playsound(src, 'sound/effects/bang.ogg', 50, TRUE)
	attack_generic(attacker, animal_damage, attacker.melee_damage_type, MELEE, play_soundeffect)
	if(!attacker.client)
		var/melee_attack_cooldown = rand(attacker.melee_attack_cooldown_min, attacker.melee_attack_cooldown_max)
		attacker.changeNext_move(melee_attack_cooldown)
	return TRUE

/obj/tgvehicle/sealed/mecha/hulk_damage()
	return 15

/obj/tgvehicle/sealed/mecha/attack_hulk(mob/living/carbon/human/user)
	. = ..()
	if(.)
		log_message("Attacked by humanoid ([user])")
		add_attack_logs(user, OCCUPANT_LOGGING, "Hulk punched mech [src]")

/obj/tgvehicle/sealed/mecha/blob_act(obj/structure/blob/B)
	log_message("Attacked by biological growth ([B])")
	take_damage(30, BRUTE, MELEE, 0, get_dir(src, B))

/obj/tgvehicle/sealed/mecha/attack_tk()
	return

/obj/tgvehicle/sealed/mecha/hitby(atom/movable/AM, skipcatch, hitpush, blocked, datum/thrownthing/throwingdatum) //wrapper
	log_message("Hit by [AM].")
	if(isitem(AM))
		var/obj/item/I = AM
		add_attack_logs(locateUID(I.thrownby), OCCUPANT_LOGGING, "threw [AM] at mech [src]")
	. = ..()

/obj/tgvehicle/sealed/mecha/bullet_act(obj/projectile/Proj) //wrapper
	log_message("Hit by [Proj.name] ([Proj.flag]).")
	add_attack_logs(Proj.firer, OCCUPANT_LOGGING, "shot [Proj.name]([Proj.flag]) at mech [src]")
//	if(Proj.shield_buster && istype(selected, /obj/item/mecha_parts/mecha_equipment/pulse_shield))
//		occupant_message(SPAN_USERDANGER("Shield breached!"))
//		selected.on_unequip()
	..()

/obj/tgvehicle/sealed/mecha/ex_act(severity, target)
	var/log_severity = "error"
	switch(severity)
		if(EXPLODE_DEVASTATE)
			log_severity = "devastating"
		if(EXPLODE_HEAVY)
			log_severity = "heavy"
		if(EXPLODE_LIGHT)
			log_severity = "light"
	log_message("Affected by [log_severity] explosion.", TRUE)
	if(prob(deflect_chance))
		severity++
		log_append_last("Armor partially absorbed shockwave.", TRUE)
	..()
	severity++
	for(var/X in equipment)
		var/obj/item/mecha_parts/mecha_equipment/ME = X
		ME.ex_act(severity)
	for(var/Y in trackers)
		var/obj/item/mecha_parts/mecha_tracking/MT = Y
		MT.ex_act(severity)
	if(pilot)
		pilot.ex_act(severity)

/obj/tgvehicle/sealed/mecha/handle_atom_del(atom/A)
	if(A == pilot)
		pilot = null
		update_icon_state()
	if(A in trackers)
		trackers -= A

/obj/tgvehicle/sealed/mecha/Destroy()
	STOP_PROCESSING(SSobj, src)
	if(pilot)
		pilot.SetSleeping(destruction_sleep_duration)
	mob_exit(pilot)
	for(var/mob/M in src) //Let's just be ultra sure
		if(is_ai(M))
			var/mob/living/silicon/ai/AI = M //AIs are loaded into the mech computer itself. When the mech dies, so does the AI. They can be recovered with an AI card from the wreck.
			AI.gib() //No wreck, no AI to recover
		else
			M.forceMove(loc)
	pilot = null
	selected = null
	for(var/obj/item/mecha_parts/mecha_equipment/E in equipment)
		E.detach(loc)
		qdel(E)
	equipment.Cut()
	QDEL_NULL(cell)
	QDEL_NULL(internal_tank)
	QDEL_NULL(radio)
	GLOB.poi_list.Remove(src)
	var/turf/T = get_turf(src)
	if(T)
		T.blind_release_air(cabin_air)
	else
		qdel(cabin_air)
	cabin_air = null
	connected_port = null
	QDEL_NULL(spark_system)
	QDEL_NULL(smoke_system)
	QDEL_LIST_CONTENTS(trackers)
	remove_from_all_data_huds()
	GLOB.mechas_list -= src //global mech list
	return ..()

//TODO
/obj/tgvehicle/sealed/mecha/emp_act(severity)
	if(emp_proof)
		return
	if(istype(selected, /obj/item/mecha_parts/mecha_equipment/pulse_shield))
//		occupant_message(SPAN_USERDANGER("Shield breached!"))
		selected.on_unequip()
	if(get_charge())
		use_power((cell.charge/3)/(severity*2))
		take_damage(30 / severity, BURN, ENERGY, 1)
	var/emp_message = stutter("Affected by electromagnetic pulse", 0, TRUE) // Fuck it, scramble it
	log_message("[emp_message]", TRUE)
	try_internal_damage(list(MECHA_INT_FIRE, MECHA_INT_TEMP_CONTROL, MECHA_INT_CONTROL_LOST, MECHA_INT_SHORT_CIRCUIT), 1)

/obj/tgvehicle/sealed/mecha/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(exposed_temperature > max_temperature)
		log_message("Exposed to dangerous temperature: [exposed_temperature]", TRUE)
		take_damage(5, BURN, 0, 1)
		try_internal_damage(list(MECHA_INT_FIRE, MECHA_INT_TEMP_CONTROL))

#undef OCCUPANT_LOGGING
