/obj/item/mecha_parts/mecha_equipment
	name = "mecha equipment"
	icon = 'icons/mecha/mecha_equipment.dmi'
	icon_state = "mecha_equip"
	force = 5
	origin_tech = "materials=2;engineering=2"
	materials = list(MAT_METAL = 10000)
	max_integrity = 300
	var/equip_cooldown = 0
	var/equip_ready = TRUE
	var/energy_drain = 0
	var/obj/tgvehicle/sealed/mecha/chassis = null
	/// Melee/Ranged bitflags
	var/range = MECHA_MELEE
	var/salvageable = TRUE
	/// Will this give an action button to select as active equipment?
	var/selectable = TRUE
	/// Is this module potentially harmful? if so it cant be used by a pacifist.
	var/harmful = FALSE
	/// Will this equipment get a prompt to call rearm() in the menu?
	var/can_rearm = FALSE

/obj/item/mecha_parts/mecha_equipment/Destroy()
	if(chassis)
		chassis.pilot_message(SPAN_DANGER("[src] is destroyed!"))
		chassis.log_append_last("[src] is destroyed.",1)
		chassis.pilot_sound(get_destroy_sound(), 50)
		detach(chassis)
	return ..()

/obj/item/mecha_parts/mecha_equipment/proc/get_destroy_sound()
	return chassis.voice_kit.critdestrsound

/obj/item/mecha_parts/mecha_equipment/proc/is_ranged()
	return range & MECHA_RANGED

/obj/item/mecha_parts/mecha_equipment/proc/is_melee()
	return range & MECHA_MELEE

// Equipment can override to provide additional information, eg weapon ammo counter.
/obj/item/mecha_parts/mecha_equipment/proc/get_equip_info()
	return

/obj/item/mecha_parts/mecha_equipment/proc/action_checks(atom/target)
	if(!target)
		return FALSE
	if(!chassis)
		return FALSE
	if(!is_ranged() && !chassis.Adjacent(target))
		return FALSE
	if(!equip_ready)
		return FALSE
	if(energy_drain && !chassis.has_charge(energy_drain))
		return FALSE
	return TRUE

/obj/item/mecha_parts/mecha_equipment/proc/action(mob/living/user, atom/target)
	return

/obj/item/mecha_parts/mecha_equipment/proc/on_unequip()
	chassis.selected = null
	return

/obj/item/mecha_parts/mecha_equipment/proc/on_equip(atom/target)
	return

/obj/item/mecha_parts/mecha_equipment/proc/start_cooldown()
	set_ready_state(FALSE)
	chassis.use_power(energy_drain)
	addtimer(CALLBACK(src, PROC_REF(set_ready_state), TRUE), equip_cooldown)

/obj/item/mecha_parts/mecha_equipment/proc/do_after_cooldown(atom/target, mob/living/user)
	if(!chassis)
		return FALSE
	var/C = chassis.loc
	set_ready_state(FALSE)
	chassis.use_power(energy_drain)
	. = do_after(user, equip_cooldown, target = target)
	set_ready_state(TRUE)
	if(!chassis || 	chassis.loc != C || src != chassis.selected || !(get_dir(chassis, target) & chassis.dir))
		return FALSE

/obj/item/mecha_parts/mecha_equipment/proc/do_after_mecha(atom/target, delay, mob/living/user)
	if(!chassis)
		return FALSE
	var/C = chassis.loc
	. = do_after(user, delay, target = target)
	if(!chassis || 	chassis.loc != C || src != chassis.selected || !(get_dir(chassis, target) & chassis.dir))
		return FALSE

/obj/item/mecha_parts/mecha_equipment/proc/can_attach(obj/tgvehicle/sealed/mecha/M)
	if(istype(M))
		if(length(M.equipment)<M.max_equip)
			return TRUE
	return FALSE

/obj/item/mecha_parts/mecha_equipment/proc/attach(obj/tgvehicle/sealed/mecha/M)
	M.equipment += src
	chassis = M
	forceMove(M)
	M.log_message("[src] initialized.")
	give_targeted_action()

/obj/item/mecha_parts/mecha_equipment/proc/give_targeted_action()
	if(!selectable)
		return
	var/datum/action/vehicle/sealed/mecha/equipment/select_action = new()
	var/list/operators = chassis.return_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT)
	for(var/mob/living/L in operators)
		if(chassis.selected == src)
			select_action.background_icon_state = "mech_bg_on"
		select_action.Grant(L, chassis, src)
	chassis.select_actions[src] = select_action

/obj/item/mecha_parts/mecha_equipment/proc/detach(atom/moveto = null)
	moveto = moveto || get_turf(chassis)
	if(Move(moveto))
		chassis.equipment -= src
		if(chassis.selected == src)
			chassis.selected = null
		remove_targeted_action()
		chassis.log_message("[src] removed from equipment.")
		chassis = null
		set_ready_state(TRUE)

/obj/item/mecha_parts/mecha_equipment/proc/remove_targeted_action()
	if(!selectable)
		return
	if(chassis.select_actions[src])
		var/datum/action/vehicle/sealed/mecha/equipment/select_action = chassis.select_actions[src]
		var/list/operators = chassis.return_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT)
		for(var/mob/living/L in operators)
			select_action.Remove(L)

/obj/item/mecha_parts/mecha_equipment/proc/rearm()
	chassis.pilot_message(SPAN_WARNING("This equipment can not be rearmed!"))
	return

/obj/item/mecha_parts/mecha_equipment/proc/set_ready_state(state)
	equip_ready = state

/obj/item/mecha_parts/mecha_equipment/proc/occupant_message(message)
	if(!chassis || !message)
		return
	chassis.pilot_message(message)

/obj/item/mecha_parts/mecha_equipment/proc/log_message(message)
	if(!chassis || !message)
		return
	chassis.log_message(message)
