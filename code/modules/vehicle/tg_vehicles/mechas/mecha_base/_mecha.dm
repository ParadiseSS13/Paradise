/obj/tgvehicle/sealed/mecha
	name = "generic mecha"
	icon = 'icons/mecha/mecha.dmi'
	icon_state = "earth" // So we know something is up.
	layer = MOB_LAYER
	move_resist = MOVE_FORCE_VERY_STRONG
	move_force = MOVE_FORCE_STRONG
	pass_flags = 0

	enter_delay = 1 // MIXTODO - Value 1 for testing, change back to 4 SECONDS

	/// Have we been activated before?
	var/activated = FALSE

	/// Did we get a bit too silly?
	var/afrozen = FALSE
	/// Are we able to walk through objects
	var/phasing = FALSE
	/// Amount of power we use while phasing, in kw
	var/phase_power = 200

	/// DMI containing greyscale emissive overlays, responsible for what parts of the mech glow in the dark
	var/emissive_appearance_icon = 'icons/mecha/mecha_emissive.dmi'
	blocks_emissive = FALSE
	infra_luminosity = 15

	armor = list(MELEE = 20, BULLET = 10, LASER = 0, ENERGY = 0, BOMB = 0, RAD = 0, FIRE = 100, ACID = 75)
	var/alist/facing_modifiers = alist(MECHA_FRONT_ARMOUR = 1.5, MECHA_SIDE_ARMOUR = 1, MECHA_BACK_ARMOUR = 0.5)
	resistance_flags = FIRE_PROOF
	cares_about_temperature = TRUE
	/// Chance to reflect projectiles or reduce the effect of ex_act().
	var/deflect_chance = 10

	var/melee_cooldown = 1 SECONDS
	/// Are we currently on punch cooldown?
	var/mecha_melee_cooldown = FALSE
	// Used for Melee Damage
	force = 5
	throwforce = 20

	/// How long between each step
	var/step_delay = 0.5 SECONDS

	/// Multiplier applied to step_delay, for abilities/whatever that affects time between steps.
	var/step_delay_mult = 1
	/// Multiplier applied to step_energy_drain, for abilities/whatever that affects step power use.
	var/step_power_mult = 1

	/// Temperature in kelvin we can withstand before it starts melting.
	var/max_temperature = 25000
	/// Can take internal damage when under this percentage of max_integrity.
	var/internal_damage_threshold = 50
	/// Internal damage bitflags.
	var/internal_damage = 0

	/// Can maints protocols be toggled?
	var/maint_access = TRUE
	var/state = MECHA_MAINT_OFF

	/// Are we currently being repaired?
	var/repairing = FALSE

	headlight_power = 6
	var/lights_power_ambient = LIGHTING_MINIMUM_POWER
	var/lights_range_ambient = MINIMUM_USEFUL_LIGHT_RANGE

	var/list/equipment = list()
	var/obj/item/mecha_parts/mecha_equipment/selected
	var/max_equip = 3
	/// List of equipment select actions for easy refreshing, Equipment = Select Action
	var/list/select_actions = list()
	var/list/default_equipment = list()

	/// Are we currently using our thrusters, if any?
	var/thrusting = FALSE
	/// Our thruster action, we only have one regardless of how many thrusters we have.
	var/datum/action/vehicle/sealed/mecha/thrusters/thrust_action

	// You need all of these access types to use the mech.
	req_access = list()
	/// Can the id panel be accessed?
	var/id_access = TRUE

	/// Cell this chassis spawns with on creation.
	var/default_cell = /obj/item/stock_parts/cell/high/plus
	var/obj/item/stock_parts/cell/cell
	/// KJ of energy used on step.
	var/step_energy_drain = 10
	/// KJ of energy used on punch.
	var/melee_energy_drain = 15

	var/emp_proof = FALSE
	var/emag_proof = FALSE

	/// String of the DNA lock on the mech, if any.
	var/dna

	/// How long does our pilot sleep on destruction of the mecha?
	var/destruction_sleep_duration = 2 SECONDS
	/// Typepath created on destruction of the mecha, if any.
	var/wreckage = null

	var/list/log = list()
	/// Keeps track of our last spammable messsage
	var/last_message = 0

	var/use_internal_tank = FALSE
	var/internal_tank_valve = ONE_ATMOSPHERE
	var/obj/machinery/atmospherics/portable/canister/internal_tank
	var/datum/gas_mixture/cabin_air
	var/obj/machinery/atmospherics/unary/portables_connector/connected_port = null

	var/obj/item/radio/radio = null
	var/obj/item/mecha_parts/mecha_tracking/tracker = null

	/// Voice kit we start with
	var/default_voice_kit = /obj/item/mecha_modkit/voice
	var/obj/item/mecha_modkit/voice/voice_kit

	var/stepsound = 'sound/mecha/mechstep.ogg'
	var/turnsound = 'sound/mecha/mechturn.ogg'

	/// Have we already given the occupant the low power warning? so we dont repeat it
	var/power_warned = FALSE

	var/datum/effect_system/spark_spread/spark_system = new
	var/datum/effect_system/smoke_spread/smoke_system = new

	hud_possible = list (DIAG_STAT_HUD, DIAG_BATT_HUD, DIAG_MECH_HUD, DIAG_TRACK_HUD)

	// Theme of the mecha UI
	var/ui_theme = "ntos"
	/// Some of the tgui themes dont exactly have the most IC friendly names.
	var/ui_theme_ic
	var/list/possible_themes = list(
		"NTos" = "ntos",
		"Terminal" = "hackerman",
		"Amber" = "amberpos",
		"Retro" = "retro",
		"Research" = "changeling",
		"Alien" = "abductor",
		"Malfunction" = "malfunction"
	)

	var/list/test = list() // MIXTODO - Remove after i get equipment ui working

// MARK: Initialization

/obj/tgvehicle/sealed/mecha/Initialize(mapload)
	. = ..()
	add_radio()
	add_cabin()
	add_airtank()
	add_cell()

	spark_system.set_up(2, 0, src)
	spark_system.attach(src)
	smoke_system.set_up(3, FALSE, src)
	smoke_system.attach(src)

	var/obj/item/mecha_modkit/voice/V = new default_voice_kit(src)
	V.install(src)

	START_PROCESSING(SSobj, src)

	GLOB.poi_list |= src
	GLOB.mechas_list += src

	prepare_huds()
	for(var/hud_key, hud in GLOB.huds)
		var/datum/atom_hud/data/diagnostic/diag_hud = hud
		if(!istype(diag_hud))
			continue
		diag_hud.add_to_hud(src)
	diag_hud_set_mechhealth()
	diag_hud_set_mechcell()
	diag_hud_set_mechstat()
	diag_hud_set_mechtracking()

	for(var/i in default_equipment)
		var/obj/item/mecha_parts/mecha_equipment/ME = new i(loc)
		if(!istype(ME))
			continue
		if(ME.can_attach(src))
			ME.attach(src)

	thrust_action = new()
	thrust_action.chassis = src
	update_icon()
	handle_ui_theme()

	return INITIALIZE_HINT_LATELOAD

/obj/tgvehicle/sealed/mecha/LateInitialize() // Automatically equip anything on our tile.
	. = ..()
	for(var/obj/item/mecha_parts/mecha_equipment/ME in loc)
		if(length(equipment) > max_equip && ME.can_attach(src))
			ME.attach(src)

// MARK: General

/obj/tgvehicle/sealed/mecha/examine(mob/user)
	. = ..()
	if(length(equipment))
		. += "It's equipped with:"
		for(var/obj/item/mecha_parts/mecha_equipment/ME in equipment)
			. += "[bicon(ME)] [ME]"

	if(emagged)
		. += "</br>[SPAN_DANGER("The mech's equipment slots spark dangerously!")]"

/obj/tgvehicle/sealed/mecha/hear_talk(mob/M, list/message_pieces)
	if((M in return_drivers()) && radio.broadcasting)
		radio.talk_into(M, message_pieces)

/obj/tgvehicle/sealed/mecha/MouseDrop_T(mob/living/M, mob/living/user)
	if(afrozen)
		to_chat(user, SPAN_WARNING("Do not enter Admin-Frozen mechs."))
		return
	if(user.incapacitated())
		return
	if(user != M)
		return
	if(length(occupants))
		to_chat(M, SPAN_WARNING("[src] is already occupied!"))
		return
	if(!ishuman(M))
		to_chat(M, SPAN_WARNING("Non-humanoid DNA detected!"))
		return
	if(dna && M.dna.unique_enzymes != dna)
		to_chat(M, SPAN_WARNING("[src] is locked!"))
		return
	if(!allowed(M))
		to_chat(M, SPAN_WARNING("[src] is locked!"))
		return
	if(user.buckled)
		to_chat(user, SPAN_WARNING("You are currently buckled and cannot move."))
		return TRUE
	if(user.has_buckled_mobs())
		to_chat(user, SPAN_WARNING("You can't enter the exosuit with other creatures attached to you!"))
		return TRUE
	visible_message(SPAN_NOTICE("[user] starts to climb into [src]"))
	. = ..()

// Some checks are repeated as they can change between the time someone starts entering and when they actually enter
/obj/tgvehicle/sealed/mecha/add_occupant(mob/M, control_flags)
	if(obj_integrity <= 0) // For if the mech is destroyed as we enter.
		to_chat(M, SPAN_WARNING("You cannot get in [src], it has been destroyed!"))
	if(driver_amount())
		to_chat(M, SPAN_DANGER("someone else was faster! Try better next time!"))
		return
	if(M.buckled)
		to_chat(M, SPAN_WARNING("You can't enter the exosuit while buckled."))
		return
	if(M.has_buckled_mobs())
		to_chat(M, SPAN_WARNING("You can't enter the exosuit with other creatures attached to you!"))
		return
	. = ..()

/obj/tgvehicle/sealed/mecha/after_add_occupant(mob/M)
	playsound(src, 'sound/machines/windowdoor.ogg', 50, 1)
	if(!activated)
		SEND_SOUND(M, sound(voice_kit.longactivationsound, volume = 50))
		activated = TRUE
	else
		SEND_SOUND(M, sound(voice_kit.nominalsound))
	auto_assign_occupant_flags(M)
	M.dir = dir
	update_icon()
	for(var/obj/item/mecha_parts/mecha_equipment/ME in equipment)
		ME.give_targeted_action()
	update_actions()
	give_alerts(M)

/obj/tgvehicle/sealed/mecha/mob_exit(mob/M, silent, randomstep)
	if(!is_ai(M))
		return ..()
	var/mob/living/silicon/ai/AI = M
	if(!AI.linked_core || QDELETED(AI.linked_core))
		to_chat(AI, SPAN_USERDANGER("Inactive core destroyed. Unable to return."))
		AI.linked_core = null
		return
	AI.deploy_action.Grant(AI)
	AI.redeploy_action.Grant(AI)
	to_chat(AI, SPAN_NOTICE("Returning to core..."))
	AI.controlled_mech = null
	if(istype(AI.eyeobj))
		AI.remote_control = AI.eyeobj
		AI.reset_perspective(AI.eyeobj)
	else
		AI.eyeobj = new /mob/camera/eye/ai(loc, AI.name, AI, AI)
	remove_occupant(AI)
	AI.eyeobj?.set_loc(AI.linked_core.loc)
	AI.forceMove(get_turf(AI.linked_core))
	qdel(AI.linked_core)

/obj/tgvehicle/sealed/mecha/remove_occupant(mob/M)
	for(var/obj/item/mecha_parts/mecha_equipment/ME in equipment)
		ME.remove_targeted_action()
	. = ..()

/obj/tgvehicle/sealed/mecha/after_remove_occupant(mob/M)
	remove_alerts(M)
	update_icon()

/obj/tgvehicle/sealed/mecha/dump_mobs(randomstep = TRUE)
	for(var/i in occupants)
		if(is_ai(i))
			continue
		mob_exit(i, randomstep = randomstep)
		if(iscarbon(i))
			var/mob/living/carbon/Carbon = i
			Carbon.Stun(4 SECONDS)

/obj/tgvehicle/sealed/mecha/dump_specific_mobs(flag, randomstep = TRUE)
	for(var/i in occupants)
		if(!(occupants[i] & flag))
			continue
		if(is_ai(i))
			continue
		mob_exit(i, randomstep = randomstep)
		if(iscarbon(i))
			var/mob/living/carbon/C = i
			C.Stun(4 SECONDS)

/obj/tgvehicle/sealed/mecha/give_alerts(mob/M)
	if(state)
		M.throw_alert("locked", /atom/movable/screen/alert/mech_maintenance)
	if(connected_port)
		M.throw_alert("mechaport", /atom/movable/screen/alert/mech_port)
	if(!cell)
		M.throw_alert("charge", /atom/movable/screen/alert/mech_nocell)

/obj/tgvehicle/sealed/mecha/remove_alerts(mob/M)
	M.clear_alert("locked")
	M.clear_alert("mechaport")
	M.clear_alert("charge")

// MARK: Misc
/obj/tgvehicle/sealed/mecha/proc/sample_dna()
	if(dna)
		clear_dna()
		return
	var/list/temp_drivers = return_drivers()
	var/mob/living/carbon/human/H = temp_drivers[1]
	if(!istype(H))
		return
	dna = H.dna.unique_enzymes

/obj/tgvehicle/sealed/mecha/proc/clear_dna()
	dna = null

/obj/tgvehicle/sealed/mecha/proc/toggle_headlights(forced)
	if(!forced)
		headlights_toggle = !headlights_toggle
	else
		headlights_toggle = forced
	if(headlights_toggle)
		set_light(headlight_range, headlight_power)
	else
		remove_light()
	playsound(src, headlights_toggle ? 'sound/weapons/gun_interactions/pistol_magin.ogg' : 'sound/weapons/gun_interactions/pistol_magout.ogg', 40, TRUE)
	update_actions()

/obj/tgvehicle/sealed/mecha/proc/toggle_tank(forced)
	if(!forced)
		use_internal_tank = !use_internal_tank
	else
		use_internal_tank = forced
	update_actions()

/obj/tgvehicle/sealed/mecha/proc/toggle_thrusters(forced)
	var/has_thruster = FALSE
	for(var/obj/item/mecha_parts/mecha_equipment/thrusters in equipment)
		has_thruster = TRUE
		break
	if(!has_thruster)
		pilot_message(SPAN_WARNING("[src] has no thrusters!"))
		return
	if(!forced)
		thrusting = !thrusting
	else
		thrusting = forced
	update_actions()

/obj/tgvehicle/sealed/mecha/proc/update_actions()
	for(var/i in occupants)
		var/list/temp_actions = occupant_actions[i]
		for(var/a in temp_actions)
			var/datum/action/vehicle/sealed/mecha/M = temp_actions[a]
			if(!istype(M))
				continue
			M.update()
	thrust_action.update()

/obj/tgvehicle/sealed/mecha/proc/handle_ui_theme(new_theme)
	if(new_theme)
		ui_theme = new_theme
	var/new_ic = ui_theme
	for(var/i in possible_themes)
		if(possible_themes[i] == ui_theme)
			new_ic = i
	ui_theme_ic = new_ic

/obj/tgvehicle/sealed/mecha/proc/reset_mults()
	step_delay_mult = initial(step_delay_mult)
	step_power_mult = initial(step_power_mult)

/obj/tgvehicle/sealed/mecha/proc/add_cell(obj/item/stock_parts/cell/C)
	if(C && istype(C))
		C.forceMove(src)
		cell = C
		return
	cell = new default_cell(src)

/obj/tgvehicle/sealed/mecha/proc/add_radio()
	radio = new(src)
	radio.name = "[src] radio"
	radio.icon = icon
	radio.icon_state = icon_state

/obj/tgvehicle/sealed/mecha/proc/add_airtank()
	internal_tank = new /obj/machinery/atmospherics/portable/canister/air(src)
	return internal_tank

/obj/tgvehicle/sealed/mecha/proc/add_cabin()
	cabin_air = new
	cabin_air.set_temperature(T20C)
	cabin_air.volume = 200
	cabin_air.set_oxygen(O2STANDARD * cabin_air.volume / (R_IDEAL_GAS_EQUATION * cabin_air.temperature()))
	cabin_air.set_nitrogen(N2STANDARD * cabin_air.volume / (R_IDEAL_GAS_EQUATION * cabin_air.temperature()))
	return cabin_air

/obj/tgvehicle/sealed/mecha/update_icon_state()
	. = ..()
	if(!driver_amount())
		dir = 2 // Open states only have a south facing sprite.
		icon_state = initial(icon_state)
		icon_state += "-open"
		return FALSE
	icon_state = initial(icon_state)
	return TRUE

/obj/tgvehicle/sealed/mecha/update_overlays()
	. = ..()
	underlays.Cut()
	underlays += emissive_appearance(emissive_appearance_icon, "[icon_state]_lightmask")
	overlays.Cut()
	if(istype(selected, /obj/item/mecha_parts/mecha_equipment/pulse_shield) && !istype(cell, /obj/item/stock_parts/cell/infinite) && driver_amount())
		overlays += mutable_appearance('icons/effects/effects.dmi', "at_shield2", MOB_LAYER + 0.01, alpha = 120)

/obj/tgvehicle/sealed/mecha/auto_assign_occupant_flags(mob/M)
	if(driver_amount() < max_drivers)
		add_control_flags(M, FULL_MECHA_CONTROL)

// MARK: Processing
/obj/tgvehicle/sealed/mecha/process()
	process_internal_damage()
	regulate_temp()
	give_air()
	update_huds()

/obj/tgvehicle/sealed/mecha/proc/process_internal_damage()
	if(!internal_damage)
		return

	if(has_internal_damage(MECHA_INT_FIRE))
		if(!has_internal_damage(MECHA_INT_TEMP_CONTROL) && prob(5))
			remove_internal_damage(MECHA_INT_FIRE)
		if(internal_tank)
			var/datum/gas_mixture/int_tank_air = internal_tank.return_obj_air()
			if(int_tank_air.return_pressure() > internal_tank.maximum_pressure && !has_internal_damage(MECHA_INT_TANK_BREACH))
				set_internal_damage(MECHA_INT_TANK_BREACH)

			if(int_tank_air && int_tank_air.return_volume() > 0)
				int_tank_air.set_temperature(min(6000 + T0C, cabin_air.temperature() + rand(10, 15)))

			if(cabin_air && cabin_air.return_volume() > 0)
				cabin_air.set_temperature(min(6000 + T0C, cabin_air.temperature() + rand(10, 15)))
				if(cabin_air.temperature() > max_temperature / 2)
					take_damage(4 / round(max_temperature / cabin_air.temperature(), 0.1), BURN, 0, 0)

	if(has_internal_damage(MECHA_INT_TANK_BREACH)) //remove some air from internal tank
		if(internal_tank)
			var/datum/gas_mixture/int_tank_air = internal_tank.return_obj_air()
			var/datum/gas_mixture/leaked_gas = int_tank_air.remove_ratio(0.10)
			var/turf/T = get_turf(src)
			if(T)
				T.blind_release_air(leaked_gas)
			else
				qdel(leaked_gas)

	if(has_internal_damage(MECHA_INT_SHORT_CIRCUIT))
		if(get_charge())
			spark_system.start()
			cell.charge -= min(20,cell.charge)
			cell.maxcharge -= min(20,cell.maxcharge)

/obj/tgvehicle/sealed/mecha/proc/regulate_temp()
	if(has_internal_damage(MECHA_INT_TEMP_CONTROL))
		return

	if(cabin_air && cabin_air.return_volume() > 0)
		var/delta = cabin_air.temperature() - T20C
		cabin_air.set_temperature(cabin_air.temperature() - max(-10, min(10, round(delta / 4, 0.1))))

/obj/tgvehicle/sealed/mecha/proc/give_air()
	if(!internal_tank)
		return

	var/datum/gas_mixture/tank_air = internal_tank.return_obj_air()

	var/release_pressure = internal_tank_valve
	var/cabin_pressure = cabin_air.return_pressure()
	var/pressure_delta = min(release_pressure - cabin_pressure, (tank_air.return_pressure() - cabin_pressure)/2)
	var/transfer_moles = 0
	if(pressure_delta > 0) //cabin pressure lower than release pressure
		if(tank_air.temperature() > 0)
			transfer_moles = pressure_delta*cabin_air.return_volume() / (cabin_air.temperature() * R_IDEAL_GAS_EQUATION)
			var/datum/gas_mixture/removed = tank_air.remove(transfer_moles)
			cabin_air.merge(removed)
	else if(pressure_delta < 0) //cabin pressure higher than release pressure
		var/datum/gas_mixture/active_tank_air = return_obj_air()
		pressure_delta = cabin_pressure - release_pressure
		if(active_tank_air)
			pressure_delta = min(cabin_pressure - active_tank_air.return_pressure(), pressure_delta)
		if(pressure_delta > 0) //if location pressure is lower than cabin pressure
			transfer_moles = pressure_delta * cabin_air.return_volume() / (cabin_air.temperature() * R_IDEAL_GAS_EQUATION)
			var/datum/gas_mixture/removed = cabin_air.remove(transfer_moles)
			if(active_tank_air)
				active_tank_air.merge(removed)
			else
				var/turf/T = get_turf(src)
				if(T)
					T.blind_release_air(removed)
				else
					qdel(removed)

// Is this all stupid and i hate it? yes, do i have the knowledge to change it? fuck no.
/obj/tgvehicle/sealed/mecha/return_obj_air()
	RETURN_TYPE(/datum/gas_mixture)
	if(use_internal_tank)
		return cabin_air
	return null

/obj/tgvehicle/sealed/mecha/return_analyzable_air()
	if(use_internal_tank)
		return cabin_air
	return null

/obj/tgvehicle/sealed/mecha/proc/toggle_connector()
	if(!connected_port)
		var/obj/machinery/atmospherics/unary/portables_connector/possible_port = locate(/obj/machinery/atmospherics/unary/portables_connector) in loc
		if(!possible_port)
			pilot_message(SPAN_NOTICE("There is no port to connect to!"))
			return
		connect(possible_port)
	else
		disconnect()

/obj/tgvehicle/sealed/mecha/proc/connect(obj/machinery/atmospherics/unary/portables_connector/new_port)
	//Make sure not already connected to something else
	if(connected_port || !istype(new_port) || new_port.connected_device)
		return FALSE

	//Make sure are close enough for a valid connection
	if(new_port.loc != loc)
		return FALSE

	//Perform the connection
	connected_port = new_port
	connected_port.connected_device = src
	connected_port.parent.reconcile_air()

	for(var/mob/M in occupants)
		M.throw_alert("mechaport", /atom/movable/screen/alert/mech_port)

	log_message("Connected to gas port.")
	return TRUE

/obj/tgvehicle/sealed/mecha/proc/disconnect()
	if(!connected_port)
		return FALSE

	connected_port.connected_device = null
	connected_port = null
	log_message("Disconnected from gas port.")
	for(var/mob/M in occupants)
		M.clear_alert("mechaport")
	return TRUE

/obj/tgvehicle/sealed/mecha/portableConnectorReturnAir()
	return internal_tank.return_obj_air()

/obj/tgvehicle/sealed/mecha/proc/update_huds()
	diag_hud_set_mechhealth()
	diag_hud_set_mechcell()
	diag_hud_set_mechstat()
	diag_hud_set_mechtracking()

// MARK: Movement
/obj/tgvehicle/sealed/mecha/relaymove(mob/living/user, direction)
	if(afrozen)
		return
	if(anchored)
		if(world.time - last_message > 20)
			pilot_message(SPAN_DANGER("Unable to move while anchored!"))
			last_message = world.time
		return
	if(state)
		if(world.time - last_message > 20)
			pilot_message(SPAN_DANGER("Unable to move with maintenance protocols in effect!"))
			last_message = world.time
		return
	if(connected_port)
		if(world.time - last_message > 20)
			pilot_message(SPAN_DANGER("Unable to move while connected to an air port!"))
			last_message = world.time
		return
	if(!get_charge())
		return
	if(get_charge() < step_energy_drain * step_power_mult)
		return
	if(phasing && get_charge() < phase_power)
		toggle_phase(FALSE)
		return
	if(is_driver(user) && canmove && (!key_type || istype(inserted_key, key_type)))
		vehicle_move(direction)
	return TRUE

/obj/tgvehicle/sealed/mecha/vehicle_move(direction, ignore_cooldown = FALSE)
	if(!COOLDOWN_FINISHED(src, cooldown_vehicle_move) && !ignore_cooldown)
		return FALSE
	if(thrusting && has_gravity(src))
		toggle_thrusters(FALSE)
		pilot_message(SPAN_NOTICE("Thrusters automatically disabled."))
	if(!Process_Spacemove(direction))
		return FALSE
	var/thruster_count = 0
	if(thrusting)
		for(var/obj/item/mecha_parts/mecha_equipment/thrusters/T in equipment)
			thruster_count++
	COOLDOWN_START(src, cooldown_vehicle_move, (step_delay * step_delay_mult / (thruster_count ? thruster_count : 1)))
	if(dir != direction)
		dir = direction
		playsound(get_turf(src), turnsound, 100, TRUE)
		return
	if(!phasing)
		var/did_step = step(src, direction)
		if(did_step)
			after_move()
	else
		forceMove(get_step(src, direction))
		use_power(phase_power)
		after_move()

/obj/tgvehicle/sealed/mecha/after_move()
	playsound(get_turf(src), stepsound, 100, TRUE)
	use_power(step_energy_drain * step_power_mult)

/obj/tgvehicle/sealed/mecha/Process_Spacemove(movement_dir, continuous_move)
	. = ..()
	if(.)
		return TRUE
	if(thrusting && movement_dir)
		new /obj/effect/particle_effect/ion_trails(get_turf(src), dir)
		return TRUE

	var/atom/movable/backup = get_spacemove_backup()
	if(backup)
		if(istype(backup) && movement_dir && !backup.anchored)
			if(backup.newtonian_move(turn(movement_dir, 180)))
				pilot_message(SPAN_NOTICE("You push off of [backup] to propel yourself."))
		return TRUE

/obj/tgvehicle/sealed/mecha/air_push(direction, strength)
	return // We're technically unanchored but we're also a wall of metal so nuh uh.

/obj/tgvehicle/sealed/mecha/Bump(atom/obstacle)
	if(throwing) // Gulp
		// Essentially, if we "breakthrough" an object while throwing we want the mecha to keep flying.
		var/breakthrough = FALSE
		if(istype(obstacle, /obj/structure/window))
			var/obj/structure/window/W = obstacle
			W.deconstruct(FALSE)
			breakthrough = TRUE

		else if(istype(obstacle, /obj/structure/grille))
			var/obj/structure/grille/G = obstacle
			G.obj_break()
			breakthrough = TRUE

		else if(istype(obstacle, /obj/structure/reagent_dispensers/fueltank))
			obstacle.ex_act(EXPLODE_DEVASTATE)

		else if(isliving(obstacle))
			var/mob/living/L = obstacle
			var/hit_sound = list('sound/weapons/genhit1.ogg','sound/weapons/genhit2.ogg','sound/weapons/genhit3.ogg')
			if(L.flags & GODMODE)
				return
			if(L.buckled)
				L.buckled = 0
			L.Weaken(5 SECONDS)
			L.apply_effect(STUTTER, 10 SECONDS)
			playsound(src, pick(hit_sound), 50, FALSE, 0)
			breakthrough = TRUE

		var/turf/targ_turf = throwing.target_turf // We grab the target turf before the parent call as it finalizes throwing and directly editing thrownthing is probably not a great idea.
		..()
		if(breakthrough && istype(targ_turf) && targ_turf != loc)
			var/targ_distance = abs((get_dist(src, targ_turf) / 2))
			var/targ_dir = get_dir(src, targ_turf)
			var/turf/real_target = get_distant_turf(get_turf(src), targ_dir, targ_distance) // We just broke through something, lets not go as far.
			throw_at(real_target, 50, throw_speed) // Real target is already calculated based on the distance to prevent being able to infinitely chain throw.

	else
		if(..())
			return
		if(isobj(obstacle))
			var/obj/O = obstacle
			if(!O.anchored)
				step(obstacle, dir)
				vehicle_move(dir, TRUE)
		else if(ismob(obstacle))
			step(obstacle, dir)
			vehicle_move(dir, TRUE)

/obj/tgvehicle/sealed/mecha/proc/toggle_phase(forced = null)
	if(forced)
		phasing = forced
	if(phasing && get_charge() < phase_power)
		return
	else
		phasing = !phasing
	. = phasing

// MARK: Ai Control
/obj/tgvehicle/sealed/mecha/attack_ai(mob/living/silicon/ai/user)
	if(!is_ai(user))
		return
	//Allows the Malf to scan a mech's status and loadout, helping it to decide if it is a worthy chariot.
	if(user.can_dominate_mechs)
		examine(user) //Get diagnostic information!
		if(tracker && tracker.ai_beacon)
			to_chat(user, SPAN_DANGER("Warning: Tracking Beacon detected. Enter at your own risk. Beacon Data:"))
			to_chat(user, "[tracker.get_mecha_info_text()]")
		//Nothing like a big, red link to make the player feel powerful!
		var/result = tgui_alert(user, "ASSUME DIRECT CONTROL?", "AI Exosuit Override", list("Assume Control", "Abort"))
		if(result == "Assume Control")
			user.attempt_mech_control(src)
	else
		examine(user)
		if(driver_amount())
			to_chat(user, SPAN_WARNING("This exosuit has a pilot and cannot be controlled."))
			return
		var/can_control_mech = FALSE
		if(tracker && tracker.ai_beacon)
			can_control_mech = TRUE
			to_chat(user, "[SPAN_NOTICE("[bicon(src)] Status of [name]:")]\n\
				[tracker.get_mecha_info_text()]")
		if(!can_control_mech)
			to_chat(user, SPAN_WARNING("You cannot control exosuits without AI control beacons installed."))
			return
		var/result = tgui_alert(user, "test", SPAN_USERDANGER("ASSUME DIRECT CONTROL?"), list("Assume Control", "Abort"))
		if(result == "Assume Control")
			user.attempt_mech_control(src)

/obj/tgvehicle/sealed/mecha/transfer_ai(interaction, mob/user, mob/living/silicon/ai/AI, obj/item/aicard/card)
	if(!..())
		return
 // Transfer from core or card to mech. Proc is called by mech.
	switch(interaction)
		if(AI_TRANS_TO_CARD) // Upload AI from mech to AI card.
			if(!maint_access) // Mech must be in maint mode to allow carding.
				to_chat(user, SPAN_WARNING("[name] must have maintenance protocols active in order to allow a transfer."))
				return
			AI = return_ai()
			if(!AI) // Mech does not have an AI for a pilot
				to_chat(user, SPAN_WARNING("No AI detected in the [name] onboard computer."))
				return
			if(AI.mind.special_role) // Malf AIs cannot leave mechs. Except through death.
				to_chat(user, SPAN_BOLDANNOUNCEIC("ACCESS DENIED."))
				return
			AI.aiRestorePowerRoutine = 0// So the AI initially has power.
			AI.control_disabled = TRUE
			AI.aiRadio.disabledAi = TRUE
			remove_occupant(AI)
			AI.forceMove(card)
			AI.controlled_mech = null
			AI.remote_control = null
			to_chat(AI, SPAN_WARNING("You have been downloaded to a mobile storage device. Wireless connection offline."))
			to_chat(user, "[SPAN_BOLDNOTICE("Transfer successful")]: [AI.name] ([rand(1000,9999)].exe) removed from [name] and stored within local memory.")
			card.held_ai = AI

		if(AI_MECH_HACK) // Called by AIs on the mech
			AI.linked_core = new /obj/structure/ai_core/deactivated(AI.loc)
			if(AI.can_dominate_mechs)
				for(var/mob/living/silicon/ai/A in occupants)
					to_chat(A, SPAN_WARNING("CRITICAL ERROR: Hostile Artificial Intelligence Invasion Detected!"))
					A.gib() // If one Malf decides to steal a mech from another AI (even other Malfs!), they are destroyed, as they have nowhere to go when replaced.
				if(driver_amount()) // Oh, I am sorry, were you using that?
					to_chat(AI, SPAN_WARNING("Pilot detected! Forced ejection initiated!"))
				pilot_message(SPAN_DANGER("You have been forcibly ejected!"))
				dump_mobs()
			ai_enter_mech(AI, interaction)

		if(AI_TRANS_FROM_CARD) // Using an AI card to upload to a mech.
			AI = card.held_ai
			if(!AI)
				to_chat(user, SPAN_WARNING("There is no AI currently installed on this device."))
				return
			else if(AI.stat || !AI.client)
				to_chat(user, SPAN_WARNING("[AI.name] is currently unresponsive, and cannot be uploaded."))
				return
			else if(driver_amount() || dna) // Normal AIs cannot steal mechs!
				to_chat(user, SPAN_WARNING("Access denied. [name] is [driver_amount() ? "currently occupied" : "secured with a DNA lock"]."))
				return
			AI.control_disabled = FALSE
			AI.aiRadio.disabledAi = FALSE
			to_chat(user, "[SPAN_BOLDNOTICE("Transfer successful")]: [AI.name] ([rand(1000,9999)].exe) installed and executed successfully. Local copy has been removed.")
			ai_enter_mech(AI, interaction)
			card.held_ai = null

//Hack and From Card interactions share some code, so leave that here for both to use.
/obj/tgvehicle/sealed/mecha/proc/ai_enter_mech(mob/living/silicon/ai/AI, interaction)
	var/mob/camera/eye/hologram/hologram_eye = AI.remote_control
	if(istype(hologram_eye))
		hologram_eye.release_control()
		qdel(hologram_eye)
	AI.aiRestorePowerRoutine = 0
	mob_enter(AI)
	AI.cancel_camera()
	AI.controlled_mech = src
	AI.remote_control = src
	AI.reset_perspective(src)
	AI.can_shunt = FALSE // ONE AI ENTERS. NO AI LEAVES.
	to_chat(AI, "[AI.can_dominate_mechs ? SPAN_BOLDNOTICE("Takeover of [name] complete! You are now permanently loaded onto the onboard computer. Do not attempt to leave the station sector!") \
	: SPAN_NOTICE("You have been uploaded to a mech's onboard computer.")]")
	to_chat(AI, SPAN_BOLDNOTICE("Use Middle-Mouse to activate mech functions and equipment. Click normally for AI interactions."))

/obj/tgvehicle/sealed/mecha/proc/return_ai()
	for(var/mob/M in occupants)
		if(is_ai(M))
			return M

// MARK: Internal Damage
/obj/tgvehicle/sealed/mecha/proc/try_internal_damage(list/possible_int_damage, ignore_threshold = FALSE)
	if(!islist(possible_int_damage) || !length(possible_int_damage))
		return
	for(var/T in possible_int_damage)
		if(internal_damage & T)
			possible_int_damage -= T
	if(prob(20))
		if(ignore_threshold || obj_integrity * 100 / max_integrity < internal_damage_threshold)
			var/int_dam_flag = safepick(possible_int_damage)
			if(int_dam_flag)
				set_internal_damage(int_dam_flag)
	if(prob(5) && length(equipment))
		if(ignore_threshold || obj_integrity * 100 / max_integrity < internal_damage_threshold)
			var/obj/item/mecha_parts/mecha_equipment/ME = safepick(equipment)
			if(ME)
				qdel(ME) // Kinda crazy that this is a qdel rather then drop but not changing it for the sake of keeping behaviour.

/obj/tgvehicle/sealed/mecha/proc/has_internal_damage(int_dam_flag = null)
	return int_dam_flag ? internal_damage & int_dam_flag : internal_damage

/obj/tgvehicle/sealed/mecha/proc/set_internal_damage(int_dam_flag)
	internal_damage |= int_dam_flag
	var/list/temp_drivers = return_drivers()
	SEND_SOUND(temp_drivers[1], sound('sound/machines/warning-buzzer.ogg'))
	diag_hud_set_mechstat()

/// Removes inputed internal damage flag.
/obj/tgvehicle/sealed/mecha/proc/remove_internal_damage(int_dam_flag)
	internal_damage &= ~int_dam_flag
	switch(int_dam_flag)
		if(MECHA_INT_TEMP_CONTROL)
			pilot_message(SPAN_NOTICE("Life support system reactivated."))
		if(MECHA_INT_FIRE)
			pilot_message(SPAN_NOTICE("Internal fire extinquished."))
		if(MECHA_INT_TANK_BREACH)
			pilot_message(SPAN_NOTICE("Damaged internal tank has been sealed."))
	diag_hud_set_mechstat()

/// Removes all internal damage.
/obj/tgvehicle/sealed/mecha/proc/clear_internal_damage()
	pilot_message(SPAN_NOTICE("All systems repaired."))
	internal_damage = 0

// MARK: Equipment & Melee
/obj/tgvehicle/sealed/mecha/proc/click_action(atom/target, mob/user, params)
	if(!driver_amount() || !is_driver(user))
		return
	if(user.incapacitated() || !get_charge())
		return
	if(phasing)
		to_chat(user, SPAN_WARNING("Unable to interact with objects while phasing."))
		return
	if(state)
		to_chat(user, SPAN_WARNING("Maintenance protocols in effect."))
		return
	if(src == target)
		to_chat(user, SPAN_WARNING("You cannot punch yourself."))
		return

	var/dir_to_target = get_dir(src, target)
	if(dir_to_target && !(dir_to_target & dir)) // Wrong direction
		to_chat(user, SPAN_WARNING("You're facing the wrong way!"))
		return

	if(has_internal_damage(MECHA_INT_CONTROL_LOST))
		target = safepick(view(3, target))
		if(!target)
			return

	if(isliving(target) && selected?.harmful && HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, SPAN_WARNING("You don't want to harm other living beings!"))
		return

	if(selected?.is_ranged())
		if(!target.Adjacent(src) || (target.Adjacent(src) && (user.a_intent == INTENT_HELP || user.a_intent == INTENT_GRAB)))
			if(user.mind?.martial_art?.no_guns)
				to_chat(user, SPAN_WARNING("[user.mind.martial_art.no_guns_message]"))
				return
			selected.action(user, target, params)
			return

		do_melee_attack(target)

	else if(selected && selected.is_melee())
		selected.action(user, target, params)
	else
		do_melee_attack(target)

/obj/tgvehicle/sealed/mecha/proc/do_melee_attack(atom/target)
	if(internal_damage & MECHA_INT_CONTROL_LOST)
		target = safepick(oview(1, src))

	if(mecha_melee_cooldown || !isatom(target) || !target.Adjacent(src))
		return
	if(!iswallturf(target) && !isliving(target) && !isobj(target))
		return
	target.mech_melee_attack(src)
	mecha_melee_cooldown = TRUE
	after_melee_attack(target)
	addtimer(VARSET_CALLBACK(src, mecha_melee_cooldown, FALSE), melee_cooldown)

/obj/tgvehicle/sealed/mecha/proc/after_melee_attack(atom/target)
	use_power(melee_energy_drain)
	return

/obj/tgvehicle/sealed/mecha/mech_melee_attack(obj/mecha/M)
	if(M.damtype == BRUTE || M.damtype == BURN)
		add_attack_logs(M.occupant, src, "Mecha-attacked with [M] ([uppertext(M.occupant.a_intent)]) ([uppertext(M.damtype)])")
		. = ..()

/obj/tgvehicle/sealed/mecha/proc/range_action(atom/target)
	return

// MARK: Power
/obj/tgvehicle/sealed/mecha/proc/get_charge()
	if(!cell)
		return 1
	return cell.charge

/obj/tgvehicle/sealed/mecha/proc/get_max_charge()
	if(!cell)
		return 1 // Return 1 for both of these in the event of a missing cell so we never end up accidentally dividing by 0 or null, at worst we get a fake value.
	return cell.maxcharge

/obj/tgvehicle/sealed/mecha/proc/has_charge(amount)
	return(get_charge() >= amount)

/obj/tgvehicle/sealed/mecha/proc/use_power(amount)
	if(!cell)
		return
	if(amount > cell.charge)
		amount = cell.charge
	cell.use(amount)
	update_cell()
	return amount

/obj/tgvehicle/sealed/mecha/proc/give_power(amount)
	if(!cell)
		return
	. = cell.give(amount)

/obj/tgvehicle/sealed/mecha/proc/update_cell()
	if(cell)
		var/cellcharge = get_charge() / get_max_charge()
		switch(cellcharge)
			if(0.75 to INFINITY)
				clear_alert("charge")
			if(0.5 to 0.75)
				throw_alert("charge", /atom/movable/screen/alert/mech_lowcell, 1)
			if(0.25 to 0.5)
				throw_alert("charge", /atom/movable/screen/alert/mech_lowcell, 2)
				if(power_warned)
					power_warned = FALSE
			if(0.01 to 0.25)
				throw_alert("charge", /atom/movable/screen/alert/mech_lowcell, 3)
				if(!power_warned)
					send_power_warning()
					power_warned = TRUE
			else
				throw_alert("charge", /atom/movable/screen/alert/mech_emptycell)
	else
		throw_alert("charge", /atom/movable/screen/alert/mech_nocell)

/obj/tgvehicle/sealed/mecha/proc/send_power_warning()
	for(var/mob/M in occupants)
		SEND_SOUND(M, sound(voice_kit.lowpowersound, volume = 50))

// MARK: Interactions
/obj/tgvehicle/sealed/mecha/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	if(state == MECHA_BATTERY_UNSCREW)
		var/obj/item/stock_parts/cell/C = used
		if(!istype(C))
			return
		if(!cell)
			if(!user.drop_item())
				return
			add_cell(C)
			to_chat(user, SPAN_NOTICE("You insert the cell into [src]."))
		else
			to_chat(user, SPAN_NOTICE("[src] already has a powercell!"))
		update_cell()
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/card/id))
		var/obj/item/card/id/card = used
		var/list/maint_options = list(
			"Toggle Maintenance Protocols : [state ? "Enabled" : "Disabled"] [maint_access ? "" : "(Locked)"]" = 1,
			"Modify Operation Keycodes [id_access ? "" : "(Locked)"]" = 2,
			"Adjust Internal Tank Valve" = 3
			)
		var/choice = tgui_input_list(user, "Select an option", "Maintenance Panel", maint_options)
		if(!choice)
			return ITEM_INTERACT_COMPLETE
		var/num = maint_options[choice]
		if(!num)
			to_chat(user, SPAN_WARNING("Error: Option Non-existant"))
			return ITEM_INTERACT_COMPLETE
		switch(num)
			if(1)
				if(!maint_access)
					to_chat(user, SPAN_WARNING("Maintenance protocols forbidden!"))
					return ITEM_INTERACT_COMPLETE
				if(!state)
					to_chat(user, SPAN_NOTICE("You enable [src]'s maintenance protocols."))
					state = MECHA_MAINT_ON
				else if(state == 1)
					to_chat(user, SPAN_NOTICE("You disable [src]'s maintenance protocols."))
					state = MECHA_MAINT_OFF
				else
					to_chat(user, SPAN_WARNING("[src]'s maintenance protocols cannot be toggled."))
			if(2)
				if(!check_access(card))
					to_chat(user, SPAN_WARNING("Access Denied."))
					return ITEM_INTERACT_COMPLETE
				/// [Desc] = [Access num]
				var/list/access_desc = list()
				/// [Desc] = [Default Ticked/Unticked]
				var/list/options = list()
				for(var/a in card.access)
					access_desc[get_access_desc(a)] = a
					options[get_access_desc(a)] = ((a in req_access) ? TRUE : FALSE)
				var/list/result = tgui_input_checkbox_list(user, "Set Keycodes", "Welcome: [card.registered_name]", options)
				if(!result)
					return ITEM_INTERACT_COMPLETE
				for(var/i in result)
					if(result[i] && !(access_desc[i] in req_access))
						req_access += access_desc[i]
					else if(!result[i] && (access_desc[i] in req_access))
						req_access -= access_desc[i]
				to_chat(user, SPAN_NOTICE("Operation Keycodes Updated"))

			if(3)
				if(!state)
					to_chat(user, SPAN_WARNING("Maintenance protocols must be enabled first!"))
					return ITEM_INTERACT_COMPLETE
				var/new_pressure = tgui_input_number(user, "Adjust internal tank valve", "Internal Tank", internal_tank_valve, round(ONE_ATMOSPHERE * 10), round(ONE_ATMOSPHERE / 10), round_value = FALSE)
				if(!new_pressure)
					return ITEM_INTERACT_COMPLETE
				internal_tank_valve = new_pressure
				to_chat(user, SPAN_NOTICE("The internal tank valve has been set to [internal_tank_valve]kPa."))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/mecha_parts/mecha_equipment))
		var/obj/item/mecha_parts/mecha_equipment/E = used
		if(!E.can_attach(src))
			to_chat(user, SPAN_WARNING("You were unable to attach [E] to [src]!")) // MIXTODO - give better feedback on why we cant attach
			return ITEM_INTERACT_COMPLETE
		if(!user.drop_item())
			to_chat(user, SPAN_WARNING("[E] is stuck to your hand!"))
			return ITEM_INTERACT_COMPLETE
		E.attach(src)
		user.visible_message(
			SPAN_NOTICE("[user] attaches [E] to [src]."),
			SPAN_NOTICE("You attach [E] to [src].")
		)
		add_fingerprint(user)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/mecha_parts/mecha_tracking))
		var/obj/item/mecha_parts/mecha_tracking/T = used
		if(tracker && tracker.type == T.type && tracker.charges_left == initial(tracker.charges_left))
			to_chat(user, SPAN_WARNING("[src] already has a [tracker.name]."))
			return ITEM_INTERACT_COMPLETE
		if(!user.drop_item())
			to_chat(user, SPAN_WARNING("[T] is stuck to your hand!"))
			return ITEM_INTERACT_COMPLETE
		if(tracker)
			to_chat(user, SPAN_NOTICE("You remove [src]'s tracking device"))
			user.put_in_hands(tracker)
		tracker = T
		T.forceMove(src)
		user.visible_message(
			SPAN_NOTICE("[user] attaches [T] to [src]."),
			SPAN_NOTICE("You attach [T] to [src].")
		)
		diag_hud_set_mechtracking()
		add_fingerprint(user)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/mecha_modkit))
		var/obj/item/mecha_modkit/K = used
		if(!user.drop_item())
			to_chat(user, SPAN_WARNING("[K] is stuck to your hand!"))
			return ITEM_INTERACT_COMPLETE
		if(istype(used, /obj/item/mecha_modkit/voice) && voice_kit)
			voice_kit.uninstall(user)
		if(K.install(src, user))
			user.visible_message(
				SPAN_NOTICE("[user] inserts [K] into [src]."),
				SPAN_NOTICE("You insert [K] to [src]."),
			)
		else
			to_chat(user, SPAN_WARNING("[src] rejected [K]"))
		add_fingerprint(user)
		return ITEM_INTERACT_COMPLETE

/obj/tgvehicle/sealed/mecha/wrench_act(mob/living/user, obj/item/I)
	if(state != MECHA_MAINT_ON && state != MECHA_BOLTS_UP)
		return
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	. = TRUE
	if(state == MECHA_MAINT_ON)
		state = MECHA_BOLTS_UP
		to_chat(user, SPAN_NOTICE("You undo the securing bolts."))
	else if(state == MECHA_BOLTS_UP)
		state = MECHA_MAINT_ON
		to_chat(user, SPAN_NOTICE("You tighten the securing bolts."))

/obj/tgvehicle/sealed/mecha/crowbar_act(mob/living/user, obj/item/I)
	if(state != MECHA_BOLTS_UP && state != MECHA_OPEN_HATCH)
		return
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	. = TRUE
	if(state == MECHA_BOLTS_UP)
		state = MECHA_OPEN_HATCH
		to_chat(user, SPAN_NOTICE("You open the hatch to the power unit"))
	else if(state == MECHA_OPEN_HATCH)
		state = MECHA_BOLTS_UP
		to_chat(user, SPAN_NOTICE("You close the hatch to the power unit"))

/obj/tgvehicle/sealed/mecha/screwdriver_act(mob/living/user, obj/item/I)
	if(state != MECHA_OPEN_HATCH && state != MECHA_BATTERY_UNSCREW)
		return
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	. = TRUE
	if(state == MECHA_OPEN_HATCH)
		if(cell)
			user.put_in_hands(cell)
			cell = null
			state = MECHA_BATTERY_UNSCREW
			to_chat(user, SPAN_NOTICE("You unscrew and pry out the powercell."))
		else
			to_chat(user, SPAN_NOTICE("There is no powercell!"))
	else if(state == MECHA_BATTERY_UNSCREW)
		if(cell)
			state = MECHA_OPEN_HATCH
			to_chat(user, SPAN_NOTICE("You screw the cell in place."))
		else
			to_chat(user, SPAN_NOTICE("There is no powercell!"))

/obj/tgvehicle/sealed/mecha/welder_act(mob/user, obj/item/I)
	if(user.a_intent == INTENT_HARM)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if((obj_integrity >= max_integrity) && !(internal_damage & MECHA_INT_TANK_BREACH))
		to_chat(user, SPAN_NOTICE("[src] is at full integrity!"))
		return
	if(repairing)
		to_chat(user, SPAN_NOTICE("[src] is currently being repaired!"))
		return
	if(!state)
		to_chat(user, SPAN_WARNING("[src] can not be repaired without maintenance protocols active!"))
		return
	WELDER_ATTEMPT_REPAIR_MESSAGE
	repairing = TRUE
	if(I.use_tool(src, user, 15, volume = I.tool_volume))
		if(internal_damage & MECHA_INT_TANK_BREACH)
			remove_internal_damage(MECHA_INT_TANK_BREACH)
			user.visible_message(SPAN_NOTICE("[user] repairs the damaged gas tank."), SPAN_NOTICE("You repair the damaged gas tank."))
		else if(obj_integrity < max_integrity)
			user.visible_message(SPAN_NOTICE("[user] repairs some damage to [name]."), SPAN_NOTICE("You repair some damage to [name]."))
			obj_integrity += min(10, max_integrity - obj_integrity)
		else
			to_chat(user, SPAN_NOTICE("[src] is at full integrity!"))
	repairing = FALSE

/obj/tgvehicle/sealed/mecha/emag_act(mob/user)
	if(emag_proof)
		to_chat(user, SPAN_WARNING("[src]'s ID slot rejects the card."))
		return
	user.visible_message(
		SPAN_NOTICE("[user] slides a card through [src]'s id slot."),
		SPAN_NOTICE("You slide the card through [src]'s ID slot, resetting the DNA and access locks.")
	)
	playsound(loc, "sparks", 100, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	dna = null
	req_access = list()
	return TRUE
